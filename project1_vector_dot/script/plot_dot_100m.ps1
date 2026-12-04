param(
    [string]$CsvPath = "$PSScriptRoot/../results/dot_100m_compute_raw.csv",
    [string]$OutputPath = "$PSScriptRoot/../build/dot_100m.png"
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms.DataVisualization
$culture = [Globalization.CultureInfo]::InvariantCulture
$rows = @(Import-Csv -LiteralPath $CsvPath | Where-Object n -eq 100000000)
$configs = foreach ($threads in 0, 1, 2, 4) {
    if ($threads -eq 0) {
        $label = 'Sequential'
        $group = @($rows | Where-Object variant -eq 'sequential')
    } else {
        $label = "OMP $threads"
        $group = @($rows | Where-Object { $_.variant -eq 'openmp' -and $_.threads -eq $threads })
    }
    if ($group.Count -ne 5 -or ($group.run | Sort-Object -Unique).Count -ne 5) {
        throw "Expected five distinct runs for $label."
    }
    $times = @($group | ForEach-Object { [double]::Parse($_.time_ms, $culture) } | Sort-Object)
    [pscustomobject]@{ Label=$label; Threads=$threads; Min=$times[0]; Median=$times[2]; Max=$times[4] }
}

$chart = New-Object System.Windows.Forms.DataVisualization.Charting.Chart
try {
    $chart.Width = 1500
    $chart.Height = 570
    $title = $chart.Titles.Add('Dot product | N = 100,000,000')
    $title.Font = New-Object Drawing.Font('Segoe UI', 18)
    $null = $chart.Titles.Add('Compute time only     /     5 runs per configuration     /     Whiskers show min-max')
    $baseline = $configs[0].Median
    $panels = 'Median time (ms)', 'Speedup (x)', 'Efficiency (%)'
    $colors = 'SteelBlue', 'Teal', 'DarkSlateBlue'
    for ($i = 0; $i -lt $panels.Count; $i++) {
        $area = $chart.ChartAreas.Add("Panel$i")
        $area.Position = New-Object System.Windows.Forms.DataVisualization.Charting.ElementPosition((1 + 33*$i), 20, 32, 75)
        $area.AxisY.Title = $panels[$i]
        $area.AxisY.Minimum = 0
        $area.AxisY.MajorGrid.LineColor = [Drawing.Color]::Gainsboro
        $area.AxisX.MajorGrid.Enabled = $false
        $area.AxisX.Interval = 1
        $bars = $chart.Series.Add("Bars$i")
        $bars.ChartArea = $area.Name
        $bars.ChartType = 'Column'
        $bars.Color = $colors[$i]
        if ($i -eq 0) {
            $range = $chart.Series.Add('MinMax')
            $range.ChartArea = $area.Name
            $range.ChartType = 'ErrorBar'
            $range.Color = 'Black'
        }
        $x = 0
        foreach ($c in $configs) {
            if ($i -gt 0 -and $c.Threads -eq 0) { continue }
            $x++
            $speedup = $baseline / $c.Median
            $value = switch ($i) { 0 { $c.Median } 1 { $speedup } 2 { 100 * $speedup / $c.Threads } }
            $point = $bars.Points.AddXY([double]$x, [double]$value)
            $bars.Points[$point].AxisLabel = $c.Label
            $bars.Points[$point].Label = $value.ToString('0.00', $culture)
            if ($i -eq 0) {
                $whisker = New-Object System.Windows.Forms.DataVisualization.Charting.DataPoint
                $whisker.XValue = $x
                $whisker.YValues = [double[]]@($c.Median, $c.Min, $c.Max)
                $null = $range.Points.Add($whisker)
                $bars.Points[$point].Label = ''
            }
        }
    }
    $path = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
    [System.IO.Directory]::CreateDirectory((Split-Path -Parent $path)) | Out-Null
    $chart.SaveImage($path, 'Png')
    Write-Host "Saved: $path"
} finally {
    $chart.Dispose()
}
