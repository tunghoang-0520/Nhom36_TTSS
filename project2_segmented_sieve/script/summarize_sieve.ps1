[CmdletBinding()]
param(
    [string[]]$InputPaths,
    [string]$OutputPath
)

$ErrorActionPreference = 'Stop'
$build = Join-Path (Split-Path -Parent $PSScriptRoot) 'build'
if (-not $InputPaths) { $InputPaths = @(Join-Path $build 'benchmark_raw.csv') }
if (-not $OutputPath) { $OutputPath = Join-Path $build 'benchmark_summary.csv' }
$OutputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
$culture = [Globalization.CultureInfo]::InvariantCulture

function Get-TimeStats {
    param($Rows, [string]$Field)

    $times = @($Rows | ForEach-Object { [double]::Parse($_.$Field, $culture) } | Sort-Object)
    $middle = [int][math]::Floor($times.Count / 2)
    $median = $times[$middle]
    if ($times.Count % 2 -eq 0) { $median = ($times[$middle - 1] + $median) / 2 }
    @{ min = $times[0]; median = $median; max = $times[-1] }
}

$data = @(Import-Csv -LiteralPath $InputPaths)
if (-not $data) { throw 'No measurements found.' }
foreach ($row in $data) {
    if ($row.benchmark -ne 'segmented_sieve' -or $row.scope -ne 'count-full-call-v1') {
        throw 'All inputs must use the segmented sieve count-full-call-v1 benchmark schema.'
    }
}

$summary = foreach ($group in ($data | Group-Object environment_id, compiler, build_flags, scope, n)) {
    if (@($group.Group.prime_count | Sort-Object -Unique).Count -ne 1) {
        throw "Prime count mismatch in group $($group.Name)."
    }

    $configs = foreach ($config in ($group.Group | Group-Object variant, segment_size, threads, schedule)) {
        if ($config.Count -lt 5) { throw "Expected at least 5 measurements for $($config.Name) in $($group.Name)." }
        if (@($config.Group.source_revision | Sort-Object -Unique).Count -ne 1) {
            throw "Source revisions differ for $($config.Name) in $($group.Name). Summarize those revisions separately."
        }
        if (@($config.Group | Group-Object batch_id, run | Where-Object Count -gt 1).Count -gt 0) {
            throw "Duplicate measurements in $($config.Name) in $($group.Name)."
        }

        $first = $config.Group[0]
        $compute = Get-TimeStats $config.Group 'compute_ms'
        $total = Get-TimeStats $config.Group 'total_ms'
        [PSCustomObject]@{
            environment_id   = $first.environment_id
            compiler         = $first.compiler
            build_flags      = $first.build_flags
            scope            = $first.scope
            source_revision  = $first.source_revision
            n                = [long]$first.n
            variant          = $first.variant
            segment_size     = $first.segment_size
            threads          = [int]$first.threads
            schedule         = $first.schedule
            runs             = $config.Count
            prime_count      = [long]$first.prime_count
            setup_median_ms  = (Get-TimeStats $config.Group 'setup_ms').median
            compute_min_ms   = $compute.min
            compute_median_ms = $compute.median
            compute_max_ms   = $compute.max
            io_median_ms     = (Get-TimeStats $config.Group 'io_ms').median
            total_min_ms     = $total.min
            total_median_ms  = $total.median
            total_max_ms     = $total.max
        }
    }

    $basic = $configs | Where-Object variant -eq 'basic'
    $seqBySegment = @{}
    foreach ($seq in ($configs | Where-Object variant -eq 'segmented_seq')) {
        $seqBySegment[$seq.segment_size] = $seq.compute_median_ms
    }
    foreach ($config in $configs) {
        $algorithmSpeedup = $parallelSpeedup = $parallelEfficiency = $null
        if ($config.compute_median_ms -gt 0) {
            if ($config.variant -eq 'segmented_seq' -and $basic.compute_median_ms -gt 0) {
                $algorithmSpeedup = $basic.compute_median_ms / $config.compute_median_ms
            }
            if ($config.variant -eq 'segmented_omp' -and $seqBySegment[$config.segment_size] -gt 0) {
                $parallelSpeedup = $seqBySegment[$config.segment_size] / $config.compute_median_ms
                $parallelEfficiency = 100 * $parallelSpeedup / $config.threads
            }
        }
        $config | Select-Object *, @{Name='algorithm_speedup'; Expression={$algorithmSpeedup}},
            @{Name='parallel_speedup'; Expression={$parallelSpeedup}},
            @{Name='parallel_efficiency_pct'; Expression={$parallelEfficiency}}
    }
}

$summary = $summary | Sort-Object environment_id, compiler, n, variant, @{Expression={[long]$_.segment_size}}, threads, schedule
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $OutputPath) | Out-Null
$summary | Export-Csv -LiteralPath $OutputPath -NoTypeInformation -Encoding UTF8
$summary | Format-Table n, variant, segment_size, threads, schedule, runs, compute_min_ms,
    compute_median_ms, compute_max_ms, algorithm_speedup, parallel_speedup -AutoSize
