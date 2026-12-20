$ErrorActionPreference = 'Stop'

$projectDir = Split-Path -Parent $PSScriptRoot
$buildDir = Join-Path $projectDir 'build'

$mingwBin = Split-Path -Parent (Get-Command g++ -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
$env:Path = "$mingwBin;$env:Path"

$generator = Join-Path $buildDir 'sinh_dl.exe'
$seqExe = Join-Path $buildDir 'seq_dot.exe'
$ompExe = Join-Path $buildDir 'par_dot.exe'

function Read-DotOutput {
    param([string[]]$Lines)

    $values = @{}
    foreach ($line in $Lines) {
        $key, $value = $line -split '=', 2
        $values[$key.Trim()] = [double]($value.Trim())
    }

    foreach ($key in @('ket_qua', 'time_ms', 'io_ms', 'total_ms')) {
        if (-not $values.ContainsKey($key)) {
            throw "Missing output field: $key"
        }
    }

    return $values
}

$sizes = @(100000, 500000, 1000000, 2000000, 5000000)
$seed = 42
$configs = @(
    @{ variant = 'sequential'; threads = 1 }
    @{ variant = 'openmp';     threads = 1 }
    @{ variant = 'openmp';     threads = 2 }
    @{ variant = 'openmp';     threads = 4 }
    @{ variant = 'openmp';     threads = 8 }
)

$rows = foreach ($n in $sizes) {
    Write-Host "Measuring N=$n"
    $inputFile = Join-Path $buildDir "vec_${n}_seed${seed}.txt"

    & $generator $n $seed $inputFile | Out-Host
    if ($LASTEXITCODE -ne 0) {
        throw "Data generation failed for N=$n (exit code $LASTEXITCODE)"
    }

    $expected = $null
    for ($run = 1; $run -le 5; $run++) {
        foreach ($config in $configs) {
            $variant = $config.variant
            $threads = $config.threads

            if ($variant -eq 'sequential') {
                $output = & $seqExe $inputFile
            } else {
                $output = & $ompExe $inputFile $threads
            }

            if ($LASTEXITCODE -ne 0) {
                throw "$variant failed for N=$n, threads=$threads, run=$run (exit code $LASTEXITCODE)"
            }

            $values = Read-DotOutput -Lines $output
            $result = $values['ket_qua']

            if ($null -eq $expected) {
                $expected = $result
            }
            if (-not ([math]::Abs($result - $expected) -le 1e-6)) {
                throw "Result mismatch for N=$n, variant=$variant, threads=$threads, run=$run"
            }

            [PSCustomObject]@{
                n        = $n
                seed     = $seed
                variant  = $variant
                threads  = $threads
                run      = $run
                result   = $result
                time_ms  = $values['time_ms']
                io_ms    = $values['io_ms']
                total_ms = $values['total_ms']
            }
        }
    }
}

$csvPath = Join-Path $buildDir 'benchmark_raw.csv'
$rows | Export-Csv -Path $csvPath -NoTypeInformation
Write-Host "Saved $($rows.Count) measurements to $csvPath"