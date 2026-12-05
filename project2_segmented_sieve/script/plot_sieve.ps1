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
$seriesColors = @('#2465AB', '#237A3C', '#BA2939')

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

function Save-ScalingChart {
    param($Rows, [string]$Metric, [string]$AxisTitle, [string]$OutputPath, [switch]$BySchedule)

    $isSpeedup = $Metric -eq 'Speedup'
    $markers = @('Circle', 'Square', 'Triangle')
    $threadCounts = @($Rows.Threads | Sort-Object -Unique)
    $chart = New-Object System.Windows.Forms.DataVisualization.Charting.Chart
    try {
        $chart.Width = 1200
        $chart.Height = 720
        $area = $chart.ChartAreas.Add('Plot')
        $area.AxisX.Title = 'Requested OpenMP threads (p)'
        $area.AxisX.Minimum = $threadCounts[0] - 0.4
        $area.AxisX.Maximum = $threadCounts[-1] + 0.4
        $area.AxisX.MajorGrid.Enabled = $false
        $area.AxisX.MajorTickMark.Enabled = $false
        foreach ($threads in $threadCounts) {
            $null = $area.AxisX.CustomLabels.Add(($threads - 0.3), ($threads + 0.3), "$threads")
        }
        $area.AxisY.Title = $AxisTitle
        $area.AxisY.Minimum = 0
        $area.AxisY.MajorGrid.LineColor = [Drawing.Color]::Gainsboro
        $legend = $chart.Legends.Add('Series')
        $legend.Docking = 'Bottom'
        $legend.Alignment = 'Center'
        $legend.Font = [Drawing.Font]::new('Segoe UI', 14)
        $area.AxisX.TitleFont = [Drawing.Font]::new('Segoe UI', 16)
        $area.AxisY.TitleFont = $area.AxisX.TitleFont
        $area.AxisX.LabelStyle.Font = $legend.Font
        $area.AxisY.LabelStyle.Font = $legend.Font
        if ($BySchedule) {
            $heading = $chart.Titles.Add('N = 50,000,000  |  B = 16,384')
            $heading.Font = $area.AxisX.TitleFont
        }

        $ideal = $chart.Series.Add($(if ($isSpeedup) { 'Ideal y = p' } else { 'Ideal 100%' }))
        $ideal.ChartType = 'Line'
        $ideal.Color = [Drawing.Color]::DimGray
        $ideal.BorderWidth = 2
        $ideal.BorderDashStyle = 'Dash'
        foreach ($threads in $threadCounts) {
            $target = if ($isSpeedup) { $threads } else { 100 }
            $null = $ideal.Points.AddXY([double]$threads, [double]$target)
        }

        $seriesGroups = if ($BySchedule) {
            @($Rows | Group-Object Schedule | Sort-Object Name)
        } else {
            @($Rows | Group-Object N | Sort-Object { [long]$_.Name })
        }
        for ($index = 0; $index -lt $seriesGroups.Count; $index++) {
            $group = $seriesGroups[$index]
            $label = if ($BySchedule) { $group.Name } else { "N = $(([long]$group.Name).ToString('N0', $culture))" }
            $color = [Drawing.ColorTranslator]::FromHtml($seriesColors[$index])
            $line = $chart.Series.Add($label)
            $line.ChartType = 'Line'
            $line.Color = $color
            $line.BorderWidth = 3
            $line.MarkerStyle = $markers[$index]
            $line.MarkerSize = 11
            if ($isSpeedup) {
                $range = $chart.Series.Add("Range $label")
                $range.ChartType = 'ErrorBar'
                $range.YValuesPerPoint = 3
                $range.Color = $color
                $range.BorderWidth = 2
                $range.IsVisibleInLegend = $false
                $range['ErrorBarStyle'] = 'Both'
                $range['PixelPointWidth'] = '16'
            }
            foreach ($row in ($group.Group | Sort-Object Threads)) {
                $null = $line.Points.AddXY([double]$row.Threads, [double]$row.$Metric)
                if ($isSpeedup) {
                    $point = New-Object System.Windows.Forms.DataVisualization.Charting.DataPoint
                    $point.XValue = $row.Threads
                    $point.YValues = [double[]]@($row.Speedup, $row.MinSpeedup, $row.MaxSpeedup)
                    $null = $range.Points.Add($point)
                }
            }
        }
        $chart.SaveImage($OutputPath, 'Png')
    } finally {
        $chart.Dispose()
    }
}

function Export-ScalingCharts {
    param($Rows, [string]$Directory)

    $segment = '16384'
    $sizes = 1000000, 10000000, 50000000
    $threadCounts = 1, 2, 4, 8
    $comparison = @(
        foreach ($size in $sizes) {
            $sameSize = @($Rows | Where-Object { $_.n -eq "$size" -and $_.segment_size -eq $segment })
            $baseline = @($sameSize | Where-Object variant -eq 'segmented_seq')
            if ($baseline.Count -ne 1) { continue }
            $seqMedian = [double]::Parse($baseline[0].compute_median_ms, $culture)
            foreach ($measurement in ($sameSize | Where-Object {
                $_.variant -eq 'segmented_omp' -and $_.schedule -in @('static', 'dynamic') -and
                    [int]$_.threads -in $threadCounts -and $_.parallel_speedup
            })) {
                $ompMin = [double]::Parse($measurement.compute_min_ms, $culture)
                $ompMax = [double]::Parse($measurement.compute_max_ms, $culture)
                if ($ompMin -le 0 -or $ompMax -lt $ompMin) { continue }
                # Keep the sequential median fixed to isolate the spread across OpenMP runs.
                [PSCustomObject]@{
                    N = $size
                    Threads = [int]$measurement.threads
                    Schedule = $measurement.schedule
                    Speedup = [double]::Parse($measurement.parallel_speedup, $culture)
                    Efficiency = [double]::Parse($measurement.parallel_efficiency_pct, $culture)
                    MinSpeedup = $seqMedian / $ompMax
                    MaxSpeedup = $seqMedian / $ompMin
                }
            }
        }
    )
    $scheduleRows = @($comparison | Where-Object N -eq 50000000)
    $hasScheduleComparison = $scheduleRows.Count -eq (2 * $threadCounts.Count) -and
        @($scheduleRows | Group-Object Schedule, Threads).Count -eq $scheduleRows.Count
    if ($hasScheduleComparison) {
        New-Item -ItemType Directory -Force -Path $Directory | Out-Null
        Save-ScalingChart $scheduleRows 'Speedup' 'Speedup S(p)' (Join-Path $Directory 'p2-schedule.png') -BySchedule
        return $true
    }

    $dynamicRows = @($comparison | Where-Object Schedule -eq 'dynamic')
    $hasScalingComparison = $dynamicRows.Count -eq ($sizes.Count * $threadCounts.Count) -and
        @($dynamicRows | Group-Object N, Threads).Count -eq $dynamicRows.Count
    if ($hasScalingComparison) {
        New-Item -ItemType Directory -Force -Path $Directory | Out-Null
        Save-ScalingChart $dynamicRows 'Speedup' 'Speedup S(p)' (Join-Path $Directory 'p2-speedup.png')
        Save-ScalingChart $dynamicRows 'Efficiency' 'Efficiency E(p) (%)' (Join-Path $Directory 'p2-efficiency.png')
    }
    return $false
}

function Save-SegmentChart {
    param($Rows, [double]$Reference, [string]$ReferenceLabel, [string]$AxisTitle, [string]$OutputPath, [switch]$WithRange)

    $sizes = @($Rows.N | Sort-Object -Unique)
    $segments = @($Rows.Segment | Sort-Object -Unique)
    $chart = New-Object System.Windows.Forms.DataVisualization.Charting.Chart
    try {
        $chart.Width = 1200
        $chart.Height = 720
        $area = $chart.ChartAreas.Add('Plot')
        $area.AxisX.Title = 'N (millions)'
        $area.AxisX.Minimum = 0.5
        $area.AxisX.Maximum = $sizes.Count + 0.5
        $area.AxisX.MajorGrid.Enabled = $false
        $area.AxisX.MajorTickMark.Enabled = $false
        for ($index = 0; $index -lt $sizes.Count; $index++) {
            $null = $area.AxisX.CustomLabels.Add(($index + 0.5), ($index + 1.5), "$($sizes[$index] / 1000000)")
        }
        $area.AxisY.Title = $AxisTitle
        $area.AxisY.Minimum = 0
        $area.AxisY.MajorGrid.LineColor = [Drawing.Color]::Gainsboro
        $legend = $chart.Legends.Add('Series')
        $legend.Docking = 'Bottom'
        $legend.Alignment = 'Center'
        $legend.Font = [Drawing.Font]::new('Segoe UI', 14)
        $area.AxisX.TitleFont = [Drawing.Font]::new('Segoe UI', 16)
        $area.AxisY.TitleFont = $area.AxisX.TitleFont
        $area.AxisX.LabelStyle.Font = $legend.Font
        $area.AxisY.LabelStyle.Font = $legend.Font

        for ($index = 0; $index -lt $segments.Count; $index++) {
            $segment = $segments[$index]
            $series = $chart.Series.Add("B = $($segment.ToString('N0', $culture))")
            $series.ChartType = 'Column'
            $series.Color = [Drawing.ColorTranslator]::FromHtml($seriesColors[$index])
            $series['DrawSideBySide'] = 'False'
            $series['PixelPointWidth'] = '60'
            if ($WithRange) {
                $range = $chart.Series.Add("Range $segment")
                $range.ChartType = 'ErrorBar'
                $range.YValuesPerPoint = 3
                $range.Color = [Drawing.Color]::Black
                $range.BorderWidth = 2
                $range.IsVisibleInLegend = $false
                $range['PixelPointWidth'] = '16'
            }
            foreach ($row in ($Rows | Where-Object Segment -eq $segment | Sort-Object N)) {
                $position = [array]::IndexOf($sizes, $row.N) + 1 + ($index - 1) * 0.25
                $null = $series.Points.AddXY([double]$position, [double]$row.Ratio)
                if ($WithRange) {
                    $point = New-Object System.Windows.Forms.DataVisualization.Charting.DataPoint
                    $point.XValue = $position
                    $point.YValues = [double[]]@($row.Ratio, $row.MinRatio, $row.MaxRatio)
                    $null = $range.Points.Add($point)
                }
            }
        }

        $referenceLine = $chart.Series.Add($ReferenceLabel)
        $referenceLine.ChartType = 'Line'
        $referenceLine.Color = [Drawing.Color]::DimGray
        $referenceLine.BorderDashStyle = 'Dash'
        $referenceLine.BorderWidth = 2
        $null = $referenceLine.Points.AddXY($area.AxisX.Minimum, $Reference)
        $null = $referenceLine.Points.AddXY($area.AxisX.Maximum, $Reference)
        $chart.SaveImage($OutputPath, 'Png')
    } finally {
        $chart.Dispose()
    }
}

function Export-SegmentCharts {
    param($Rows, [string]$Directory)

    $sizes = '1000000', '10000000', '50000000'
    $segments = '16384', '65536', '262144'
    $segmented = @($Rows | Where-Object { $_.n -in $sizes -and $_.segment_size -in $segments })
    $sequential = @(
        foreach ($baseline in ($Rows | Where-Object { $_.variant -eq 'basic' -and $_.n -in $sizes })) {
            $basicMedian = [double]::Parse($baseline.compute_median_ms, $culture)
            foreach ($row in ($segmented | Where-Object {
                $_.n -eq $baseline.n -and $_.variant -eq 'segmented_seq' -and $_.algorithm_speedup
            })) {
                $seqMin = [double]::Parse($row.compute_min_ms, $culture)
                $seqMax = [double]::Parse($row.compute_max_ms, $culture)
                if ($seqMin -le 0 -or $seqMax -lt $seqMin) { continue }
                [PSCustomObject]@{
                    N = [long]$row.n
                    Segment = [long]$row.segment_size
                    Ratio = [double]::Parse($row.algorithm_speedup, $culture)
                    MinRatio = $basicMedian / $seqMax
                    MaxRatio = $basicMedian / $seqMin
                }
            }
        }
    )
    $parallel = @(
        foreach ($row in ($segmented | Where-Object {
            $_.variant -eq 'segmented_omp' -and $_.schedule -eq 'dynamic' -and
                $_.threads -eq '8' -and $_.parallel_speedup
        })) {
            [PSCustomObject]@{
                N = [long]$row.n
                Segment = [long]$row.segment_size
                Ratio = [double]::Parse($row.parallel_speedup, $culture)
            }
        }
    )

    $expected = $sizes.Count * $segments.Count
    if ($sequential.Count -eq $expected -and @($sequential | Group-Object N, Segment).Count -eq $expected) {
        New-Item -ItemType Directory -Force -Path $Directory | Out-Null
        Save-SegmentChart $sequential 1 'Reference 1x' 'T_basic / T_seg(B)' (Join-Path $Directory 'p2-segment-seq.png') -WithRange
    }
    if ($parallel.Count -eq $expected -and @($parallel | Group-Object N, Segment).Count -eq $expected) {
        New-Item -ItemType Directory -Force -Path $Directory | Out-Null
        Save-SegmentChart $parallel 8 'Ideal 8x' 'T_seg(B) / T_omp(B)' (Join-Path $Directory 'p2-segment-omp.png')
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
    $figureDirectory = Join-Path $OutputDirectory "figures$suffix"
    $exportedScheduleComparison = Export-ScalingCharts $rows $figureDirectory
    if ($exportedScheduleComparison) { continue }
    Export-SegmentCharts $rows $figureDirectory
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
