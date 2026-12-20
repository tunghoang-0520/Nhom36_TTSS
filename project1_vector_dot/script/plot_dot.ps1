[CmdletBinding()]
param(
    [string]$SummaryPath,
    [string]$OutputDirectory
)

$ErrorActionPreference = 'Stop'
$build = Join-Path (Split-Path -Parent $PSScriptRoot) 'build'
if (-not $SummaryPath) { $SummaryPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'results/benchmark_summary.csv' }
if (-not $OutputDirectory) { $OutputDirectory = $build }
$OutputDirectory = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
Add-Type -AssemblyName System.Windows.Forms.DataVisualization
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
$culture = [Globalization.CultureInfo]::InvariantCulture

function Save-ColumnChart {
    param($Rows, [string]$XField, [string]$YField, [string]$XTitle, [string]$YTitle,
        [string]$Title, [string]$OutputName)

    $chart = New-Object System.Windows.Forms.DataVisualization.Charting.Chart
    try {
        $chart.Width = 1580
        $chart.Height = 760
        $area = $chart.ChartAreas.Add('Plot')
        $area.AxisX.Title = $XTitle
        $area.AxisX.Interval = 1
        $area.AxisX.MajorGrid.Enabled = $false
        $area.AxisY.Title = $YTitle
        $area.AxisY.Minimum = 0

        $area.AxisY.MajorGrid.LineColor = [Drawing.Color]::Gainsboro
        $legend = $chart.Legends.Add('Series')
        $legend.Docking = 'Bottom'
        $heading = $chart.Titles.Add($Title)
        $heading.Font = New-Object Drawing.Font("Segoe UI", 16)
        $xValues = @($Rows | ForEach-Object { [long]$_.$XField } | Sort-Object -Unique)
        foreach ($group in ($Rows | Group-Object series | Sort-Object { if ($XField -eq 'threads') { [long]$_.Group[0].n } else { [array]::IndexOf(@('Sequential', 'OMP 1', 'OMP 2', 'OMP 4', 'OMP 8'), $_.Name) } })) {
            $series = $chart.Series.Add($group.Name)
            $series.ChartType = 'Column'
            $series.IsValueShownAsLabel = $true
            $series.LabelFormat = if ($YField -eq 'median_ms') { '0.000' } else { '0.00' }
            $series.Font = New-Object Drawing.Font("Segoe UI", 10)
            foreach ($row in ($group.Group | Sort-Object { [long]$_.$XField })) {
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

$sizes = 100000, 500000, 1000000, 2000000, 5000000
$summary = @(Import-Csv -LiteralPath $SummaryPath | Where-Object { [long]$_.n -in $sizes })
if (-not $summary) { throw 'No summary data found.' }
$timings = $summary | Select-Object *, @{Name='series'; Expression={
    if ($_.variant -eq 'sequential') { 'Sequential' } else { "OMP $($_.threads)" }
}}
Save-ColumnChart $timings n median_ms 'Vector length N' 'Median compute time (ms)' 'Dot product: compute time' 'dot_time.png'

$parallel = $summary | Where-Object variant -eq 'openmp' |
    Select-Object *, @{Name='series'; Expression={ "N=$(([long]$_.n).ToString('N0', $culture))" }}
if ($parallel) {
    Save-ColumnChart $parallel threads speedup 'Threads' 'Speedup (x)' 'Dot product: speedup over sequential' 'dot_speedup.png'
    Save-ColumnChart $parallel threads efficiency_pct 'Threads' 'Efficiency (%)' 'Dot product: parallel efficiency' 'dot_efficiency.png'
}
