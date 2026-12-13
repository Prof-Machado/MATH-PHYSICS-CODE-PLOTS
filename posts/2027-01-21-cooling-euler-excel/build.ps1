$dir = $PSScriptRoot
$xl = New-Object -ComObject Excel.Application
$xl.Visible = $false
$xl.DisplayAlerts = $false
$oldSys = $xl.UseSystemSeparators
$oldDec = $xl.DecimalSeparator
$oldTho = $xl.ThousandsSeparator
try {
  $xl.DecimalSeparator = '.'
  $xl.ThousandsSeparator = ','
  $xl.UseSystemSeparators = $false
  $wb = $xl.Workbooks.Add()
  $ws = $wb.Worksheets.Item(1)
  $ws.Name = 'Cooling'
  $labels = 'Parameter','T0 (°C)','Ta (°C)','k (1/min)','h (min)'
  for ($i = 0; $i -lt 5; $i++) { $ws.Range("A$($i + 1)").Value2 = $labels[$i] }
  $ws.Range('B1').Value2 = 'Value'
  $ws.Range('B2').Value2 = 90
  $ws.Range('B3').Value2 = 20
  $ws.Range('B4').Value2 = 0.1
  $ws.Range('B5').Value2 = 2
  $ws.Range('C1').Value2 = 't (min)'
  $ws.Range('D1').Value2 = 'Euler (°C)'
  $ws.Range('E1').Value2 = 'Exact (°C)'
  $ws.Range('F1').Value2 = 'Error'
  $ws.Range('C2').Value2 = 0
  $ws.Range('C3:C17').Formula = '=C2+$B$5'
  $ws.Range('D2').Formula = '=$B$2'
  $ws.Range('D3:D17').Formula = '=D2-$B$4*(D2-$B$3)*$B$5'
  $ws.Range('E2:E17').Formula = '=$B$3+($B$2-$B$3)*EXP(-$B$4*C2)'
  $ws.Range('F2:F17').Formula = '=ABS(D2-E2)'
  $ws.Range('D2:F17').NumberFormat = '0.00'
  $ws.Range('A1:F1').Font.Bold = $true
  $co = $ws.ChartObjects().Add(0, 0, 640, 420)
  $ch = $co.Chart
  $ch.ChartType = 74
  while ($ch.SeriesCollection().Count -gt 0) { $ch.SeriesCollection(1).Delete() }
  $e = $ch.SeriesCollection().NewSeries()
  $e.Name = 'Exact'
  $e.XValues = $ws.Range('C2:C17')
  $e.Values = $ws.Range('E2:E17')
  $e.ChartType = 73
  $e.Format.Line.Weight = 3
  $s = $ch.SeriesCollection().NewSeries()
  $s.Name = 'Euler (h = 2 min)'
  $s.XValues = $ws.Range('C2:C17')
  $s.Values = $ws.Range('D2:D17')
  $s.ChartType = 74
  $s.MarkerStyle = 8
  $s.MarkerSize = 8
  $s.Format.Line.Weight = 1.5
  $ch.Axes(1).MinimumScale = 0
  $ch.Axes(1).MaximumScale = 30
  $ch.Axes(1).MajorUnit = 5
  $ch.Axes(2).MinimumScale = 20
  $ch.Axes(2).MaximumScale = 90
  $ch.Axes(2).MajorUnit = 10
  $ch.HasTitle = $true
  $ch.ChartTitle.Text = "Newton's law of cooling: Euler vs. exact solution"
  $ch.ChartTitle.Format.TextFrame2.TextRange.Font.Size = 16
  $ch.Axes(1).HasTitle = $true
  $ch.Axes(1).AxisTitle.Text = 'Time t (min)'
  $ch.Axes(2).HasTitle = $true
  $ch.Axes(2).AxisTitle.Text = 'Temperature T (°C)'
  $ch.Axes(1).TickLabels.Font.Size = 14
  $ch.Axes(2).TickLabels.Font.Size = 14
  $ch.Axes(1).AxisTitle.Font.Size = 15
  $ch.Axes(2).AxisTitle.Font.Size = 15
  $ch.Axes(2).TickLabels.NumberFormat = '0'
  $ch.HasLegend = $true
  $ch.Legend.Position = -4152
  $ch.Legend.IncludeInLayout = $false
  $ch.Legend.Top = 70
  $ch.Legend.Left = 400
  $ch.Legend.Font.Size = 14
  $ch.Export((Join-Path $dir 'grafico.png')) | Out-Null
  $rows = foreach ($r in 1..17) { (1..6 | ForEach-Object { $ws.Cells.Item($r, $_).Formula.Replace([string][char]10, "\n") }) -join "`t" }
  [IO.File]::WriteAllLines((Join-Path $dir 'formulas.tsv'), $rows, (New-Object Text.UTF8Encoding $false))
  foreach ($r in 2..17) { "t=" + $ws.Range("C$r").Value2 + " euler=" + $ws.Range("D$r").Value2 + " exact=" + $ws.Range("E$r").Value2 }
  $tmp = Join-Path $env:TEMP 'cooling_euler.xlsx'
  $wb.SaveAs($tmp, 51)
  $wb.Close($false)
  Copy-Item $tmp (Join-Path $dir 'cooling_euler.xlsx') -Force
  Remove-Item $tmp
} finally {
  $xl.DecimalSeparator = $oldDec
  $xl.ThousandsSeparator = $oldTho
  $xl.UseSystemSeparators = $oldSys
  "restored sys=" + $xl.UseSystemSeparators + " (original " + $oldSys + ")"
  $xl.Quit()
  $e = $s = $ch = $co = $ws = $wb = $null
  [GC]::Collect()
  [GC]::WaitForPendingFinalizers()
  [void][Runtime.InteropServices.Marshal]::ReleaseComObject($xl)
  $xl = $null
  [GC]::Collect()
  [GC]::WaitForPendingFinalizers()
}
