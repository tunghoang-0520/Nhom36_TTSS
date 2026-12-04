[CmdletBinding()]
param(
    [string]$SummaryPath,
    [string]$OutputDirectory
)

$ErrorActionPreference = 'Stop'
$build = Join-Path (Split-Path -Parent $PSScriptRoot) 'build'
if (-not $SummaryPath) { $SummaryPath = Join-Path $build 'benchmark_summary.csv' }
if (-not $OutputDirectory) { $OutputDirectory = $build }
$OutputDirectory = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
Add-Type -AssemblyName System.Windows.Forms.DataVisualization
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
$culture = [Globalization.CultureInfo]::InvariantCulture

function Save-LineChart {
    param($Rows, [string]$XField, [string]$YField, [string]$XTitle, [string]$YTitle,
        [string]$Title, [string]$OutputName, [switch]$LogScale)

    $chart = New-Object System.Windows.Forms.DataVisualization.Charting.Chart
    try {
        $chart.Width = 1100
        $chart.Height = 680
        $area = $chart.ChartAreas.Add('Plot')
        $area.AxisX.Title = $XTitle
        $area.AxisX.Interval = 1
        $area.AxisX.MajorGrid.Enabled = $false
        $area.AxisY.Title = $YTitle
        $area.AxisY.IsLogarithmic = $LogScale.IsPresent
        $area.AxisY.MajorGrid.LineColor = [Drawing.Color]::Gainsboro
        $legend = $chart.Legends.Add('Series')
        $legend.Docking = 'Bottom'
        $null = $chart.Titles.Add($Title)
        $xValues = @($Rows | ForEach-Object { [long]$_.$XField } | Sort-Object -Unique)
        foreach ($group in ($Rows | Group-Object series)) {
            $series = $chart.Series.Add($group.Name)
            $series.ChartType = 'Line'
            $series.BorderWidth = 3
            $series.MarkerStyle = 'Circle'
            $series.MarkerSize = 8
            foreach ($row in $group.Group) {
                $x = [long]$row.$XField
                $position = [array]::IndexOf($xValues, $x) + 1
                $y = [double]::Parse($row.$YField, $culture)
                $point = $series.Points.AddXY([double]$position, $y)
                $series.Points[$point].AxisLabel = $x.ToString('N0', $culture)
            }
        }
        $chart.SaveImage((Join-Path $OutputDirectory $OutputName), 'Png')
    } finally {
        $chart.Dispose()
    }
}

$summary = @(Import-Csv -LiteralPath $SummaryPath)
if (-not $summary) { throw 'No summary data found.' }
$parallelMetrics = @(
    @{ Field = 'compute_median_ms'; AxisTitle = 'Median compute time (ms)'; FileLabel = 'median' }
    @{ Field = 'parallel_speedup'; AxisTitle = 'Speedup (x)'; FileLabel = 'speedup' }
    @{ Field = 'parallel_efficiency_pct'; AxisTitle = 'Efficiency (%)'; FileLabel = 'efficiency' }
)
$environments = @($summary | Group-Object environment_id, compiler, build_flags, scope)
for ($index = 0; $index -lt $environments.Count; $index++) {
    $rows = $environments[$index].Group
    $environmentId = $rows[0].environment_id
    $suffix = if ($environments.Count -gt 1) { '-' + ($index + 1) } else { '' }
    $sequential = @($rows | Where-Object { $_.variant -in @('basic', 'segmented_seq') } |
        Select-Object *, @{Name='series'; Expression={
            if ($_.variant -eq 'basic') { 'Basic' } else { "Segmented seq B=$($_.segment_size)" }
        }})
    if ($sequential) {
        Save-LineChart $sequential n compute_median_ms 'N (categorical)' 'Median compute time (ms, log scale)' `
            "Sequential sieve comparison - $environmentId" "benchmark_compute$suffix.png" -LogScale
    }

    $parallel = @($rows | Where-Object { $_.variant -eq 'segmented_omp' })
    foreach ($config in ($parallel | Group-Object n, segment_size)) {
        $first = $config.Group[0]
        $series = @($config.Group | Select-Object *, @{Name='series'; Expression={$_.schedule}})
        $title = "Parallel sieve N=$($first.n), B=$($first.segment_size) - $environmentId"
        foreach ($metric in $parallelMetrics) {
            $field = $metric.Field
            $metricRows = @($series | Where-Object { $_.$field })
            if ($metricRows) {
                $fileName = "benchmark_$($metric.FileLabel)_n$($first.n)_b$($first.segment_size)$suffix.png"
                Save-LineChart $metricRows threads $field 'Requested threads (categorical)' $metric.AxisTitle $title $fileName
            }
        }
    }
}
