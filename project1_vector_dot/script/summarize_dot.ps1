$ErrorActionPreference = 'Stop'

$projectDir = Split-Path -Parent $PSScriptRoot
$buildDir = Join-Path $projectDir 'build'
$data = Import-Csv (Join-Path $buildDir 'benchmark_raw.csv')

$summary = foreach ($sizeGroup in ($data | Group-Object n)) {
    $configs = foreach ($group in ($sizeGroup.Group | Group-Object variant, threads)) {
        $times = @($group.Group | ForEach-Object { [double]$_.time_ms } | Sort-Object)
        $count = $times.Count
        if ($count -lt 5) {
            throw "N=$($sizeGroup.Name), $($group.Name): expected at least 5 measurements"
        }

        $middle = [int][math]::Floor($count / 2)
        $median = $times[$middle]
        if ($count % 2 -eq 0) {
            $median = ($times[$middle - 1] + $times[$middle]) / 2
        }

        $first = $group.Group[0]
        [PSCustomObject]@{
            n         = [int]$first.n
            variant   = $first.variant
            threads   = [int]$first.threads
            runs      = $count
            min_ms    = $times[0]
            median_ms = $median
            max_ms    = $times[-1]
        }
    }

    $baseline = $configs | Where-Object variant -eq 'sequential'
    foreach ($config in $configs) {
        $speedup = $null
        $efficiency = $null
        if ($config.variant -eq 'openmp' -and $config.median_ms -gt 0) {
            $speedup = $baseline.median_ms / $config.median_ms
            $efficiency = 100 * $speedup / $config.threads
        }

        $config | Select-Object *, @{Name='speedup'; Expression={$speedup}},
            @{Name='efficiency_pct'; Expression={$efficiency}}
    }
}

$summary | Export-Csv (Join-Path $buildDir 'benchmark_summary.csv') -NoTypeInformation
$summary | Format-Table -AutoSize