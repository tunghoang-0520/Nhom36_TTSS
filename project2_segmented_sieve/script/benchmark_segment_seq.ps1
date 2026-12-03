param(
    [ValidateSet(10000000, 100000000)]
    [int]$N = 100000000
)

$ErrorActionPreference = 'Stop'
$projectDir = Split-Path -Parent $PSScriptRoot
$exe = Join-Path $projectDir 'build/sieve_seq.exe'
$csv = Join-Path $projectDir 'results/segment_seq_raw.csv'
$expectedCount = if ($N -eq 10000000) { 664579 } else { 5761455 }
$sizes = 16384, 32768, 65536

if ((Test-Path $csv) -and (Import-Csv $csv | Where-Object { $_.N -eq "$N" })) {
    throw "CSV already contains N=$N. Stopping to avoid duplicate runs."
}

# Warm up once for each segment size.
foreach ($size in $sizes) {
    $output = & $exe $N $size
    if ($LASTEXITCODE -ne 0 -or $output -ne "N=$N seg=$size count=$expectedCount") {
        throw "Warm-up failed for segment_size=$size (output: $output)"
    }
}

# Measure the full process, including startup, as in the previous experiment.
$results = foreach ($run in 1..5) {
    foreach ($size in ($sizes | Get-Random -Count $sizes.Count)) {
        $timer = [System.Diagnostics.Stopwatch]::StartNew()
        $output = & $exe $N $size
        $timer.Stop()

        if ($LASTEXITCODE -ne 0 -or $output -ne "N=$N seg=$size count=$expectedCount") {
            throw "Run $run failed for segment_size=$size (output: $output)"
        }
        [pscustomobject]@{
            N = $N
            segment_size = $size
            run = $run
            total_ms = $timer.Elapsed.TotalMilliseconds
        }
    }
}

$results | Export-Csv $csv -Append -NoTypeInformation -Encoding UTF8

foreach ($size in $sizes) {
    $times = @($results | Where-Object segment_size -eq $size | Sort-Object total_ms)
    [pscustomobject]@{
        SegmentSize = $size
        MinMs = [math]::Round($times[0].total_ms, 2)
        MedianMs = [math]::Round($times[2].total_ms, 2)
        MaxMs = [math]::Round($times[4].total_ms, 2)
    }
}
