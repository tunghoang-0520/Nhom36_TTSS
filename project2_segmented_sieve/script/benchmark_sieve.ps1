[CmdletBinding()]
param(
    [long[]]$Sizes = @(1000000, 10000000, 50000000),
    [long[]]$SegmentSizes = @(16384, 65536, 262144),
    [int[]]$Threads = @(1, 2, 4, 8),
    [ValidateSet('basic', 'segmented_seq', 'segmented_omp')][string[]]$Variants = @('basic', 'segmented_seq', 'segmented_omp'),
    [ValidateRange(5, 2147483647)][int]$Runs = 5,
    [string]$EnvironmentId,
    [string]$OutputPath,
    [switch]$CompareSchedules
)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$build = Join-Path $project 'build'
$binaryName = if ($CompareSchedules) { 'benchmark_sieve_schedules.exe' } else { 'benchmark_sieve.exe' }
$binary = Join-Path $build $binaryName
if (-not $OutputPath) {
    $rawName = if ($CompareSchedules) { 'benchmark_schedule_raw.csv' } else { 'benchmark_raw.csv' }
    $OutputPath = Join-Path $build $rawName
}
$OutputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)

if (-not $Sizes -or ($Sizes | Where-Object { $_ -lt 2 }) -or -not $Variants) {
    throw 'Provide at least one variant and one value of N >= 2.'
}
if (($Variants -contains 'segmented_seq' -or $Variants -contains 'segmented_omp') -and
    (-not $SegmentSizes -or ($SegmentSizes | Where-Object { $_ -lt 1 }))) {
    throw 'Provide positive segment sizes for segmented variants.'
}
if ($Variants -contains 'segmented_omp' -and (-not $Threads -or ($Threads | Where-Object { $_ -lt 1 }))) {
    throw 'Provide positive thread counts for segmented_omp.'
}
if ($CompareSchedules -and ('segmented_seq' -notin $Variants -or 'segmented_omp' -notin $Variants)) {
    throw 'Schedule comparison requires both segmented_seq and segmented_omp.'
}

$compiler = (Get-Command g++ -CommandType Application).Source
$compilerVersion = (& $compiler --version | Select-Object -First 1).Trim()
$buildFlags = @('-std=c++17', '-O2', '-fopenmp', '-Wall', '-Wextra')
if ($CompareSchedules) { $buildFlags += '-DSIEVE_BENCHMARK_RUNTIME_SCHEDULE' }
$revision = (git -C $project rev-parse --short HEAD)
if ($LASTEXITCODE -ne 0) { throw 'Could not identify the source revision.' }
if (-not $EnvironmentId) {
    $hash = [System.Security.Cryptography.SHA256]::Create()
    try {
        $machineName = [Text.Encoding]::UTF8.GetBytes([Environment]::MachineName)
        $EnvironmentId = 'win-' + ([BitConverter]::ToString($hash.ComputeHash($machineName))).Replace('-', '').Substring(0, 12)
    } finally {
        $hash.Dispose()
    }
}

New-Item -ItemType Directory -Force -Path $build | Out-Null
& $compiler @buildFlags (Join-Path $PSScriptRoot 'benchmark_sieve.cpp') `
    (Join-Path $project 'src/sieve_basic.cpp') (Join-Path $project 'src/sieve_seq.cpp') `
    (Join-Path $project 'src/sieve_omp.cpp') -o $binary
if ($LASTEXITCODE -ne 0) { throw "Benchmark build failed (exit $LASTEXITCODE)." }

$culture = [Globalization.CultureInfo]::InvariantCulture
function Read-Measurement {
    param([string[]]$CommandArgs)

    $output = & $binary @CommandArgs
    if ($LASTEXITCODE -ne 0 -or @($output).Count -ne 1) {
        throw "Benchmark failed for $($CommandArgs -join ' ') (exit $LASTEXITCODE)."
    }
    $fields = $output -split ','
    if ($fields.Count -ne 5) { throw "Invalid benchmark output: $output" }

    $count = [long]::Parse($fields[0], $culture)
    foreach ($field in $fields[1..4]) {
        $time = [double]::Parse($field, $culture)
        if ($time -lt 0 -or [double]::IsNaN($time) -or [double]::IsInfinity($time)) {
            throw "Invalid timing value in benchmark output: $output"
        }
    }
    [PSCustomObject]@{
        count = $count
        setup_ms = $fields[1]
        compute_ms = $fields[2]
        io_ms = $fields[3]
        total_ms = $fields[4]
    }
}

$schedules = if ($CompareSchedules) { 'static', 'dynamic' } else { 'dynamic' }
$configs = @(
    if ($Variants -contains 'basic') {
        @{ variant = 'basic'; segment = $null; threads = 1; schedule = '' }
    }
    foreach ($segment in ($SegmentSizes | Sort-Object -Unique)) {
        if ($Variants -contains 'segmented_seq') {
            @{ variant = 'segmented_seq'; segment = $segment; threads = 1; schedule = '' }
        }
        if ($Variants -contains 'segmented_omp') {
            foreach ($threadCount in ($Threads | Sort-Object -Unique)) {
                foreach ($schedule in $schedules) {
                    @{ variant = 'segmented_omp'; segment = $segment; threads = $threadCount; schedule = $schedule }
                }
            }
        }
    }
)

$knownCounts = @{ 1000000L = 78498; 10000000L = 664579; 50000000L = 3001134 }
$batch = [guid]::NewGuid().ToString('N')
$originalPath = $env:Path
$originalSchedule = $env:OMP_SCHEDULE
try {
    $env:Path = (Split-Path -Parent $compiler) + [IO.Path]::PathSeparator + $originalPath
    $rows = @(
        foreach ($n in ($Sizes | Sort-Object -Unique)) {
            Write-Host "Measuring N=$n ($Runs runs per configuration)"
            $expected = $knownCounts[$n]
            if ($null -eq $expected) {
                $expected = (Read-Measurement -CommandArgs @('basic', "$n")).count
            }
            for ($run = 0; $run -le $Runs; $run++) {
                foreach ($config in $configs) {
                    $commandArgs = switch ($config.variant) {
                        'basic' { 'basic'; "$n" }
                        'segmented_seq' { 'segmented_seq'; "$n"; "$($config.segment)" }
                        'segmented_omp' { 'segmented_omp'; "$n"; "$($config.segment)"; "$($config.threads)" }
                    }
                    if ($CompareSchedules -and $config.variant -eq 'segmented_omp') {
                        $env:OMP_SCHEDULE = if ($config.schedule -eq 'static') { 'static' } else { 'dynamic,1' }
                    }
                    $values = Read-Measurement -CommandArgs $commandArgs
                    if ($values.count -ne $expected) {
                        throw "Wrong prime count for $($config.variant), N=$n, segment=$($config.segment), run=$run. Expected $expected, got $($values.count)."
                    }
                    if ($run -eq 0) { continue }

                    [PSCustomObject]@{
                        benchmark      = 'segmented_sieve'
                        scope          = 'count-full-call-v1'
                        environment_id = $EnvironmentId
                        compiler       = $compilerVersion
                        build_flags    = $buildFlags -join ' '
                        source_revision = $revision
                        batch_id       = $batch
                        variant        = $config.variant
                        n              = $n
                        segment_size   = $config.segment
                        threads        = $config.threads
                        schedule       = $config.schedule
                        run            = $run
                        prime_count    = $values.count
                        setup_ms       = $values.setup_ms
                        compute_ms     = $values.compute_ms
                        io_ms          = $values.io_ms
                        total_ms       = $values.total_ms
                    }
                }
            }
        }
    )
} finally {
    $env:Path = $originalPath
    if ($CompareSchedules) { $env:OMP_SCHEDULE = $originalSchedule }
}

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $OutputPath) | Out-Null
$rows | Export-Csv -LiteralPath $OutputPath -NoTypeInformation -Encoding UTF8
Write-Host "Saved $($rows.Count) measurements to $OutputPath"
