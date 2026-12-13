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
  $ws.Name = 'Decay'
  $ws.Range('A1').Value2 = 'Parameter'
  $ws.Range('B1').Value2 = 'Value'
  $ws.Range('A2').Value2 = 'N0'
  $ws.Range('B2').Value2 = 1000
  $ws.Range('A3').Value2 = 'Half-life (years)'
  $ws.Range('B3').Value2 = 5730
  $ws.Range('A4').Value2 = 'Lambda (1/year)'
  $ws.Range('B4').Formula = '=LN(2)/B3'
  $ws.Range('D1').Value2 = 't (years)'
  $ws.Range('E1').Value2 = 'N(t)'
  for ($i = 0; $i -le 12; $i++) { $ws.Range("D$($i + 2)").Value2 = 2500 * $i }
  $ws.Range('E2:E14').Formula = '=$B$2*EXP(-$B$4*D2)'
  $ws.Range('B4').NumberFormat = '0.000000'
  $ws.Range('E2:E14').NumberFormat = '0.0'
  $ws.Range('A1:E1').Font.Bold = $true
  $co = $ws.ChartObjects().Add(0, 0, 640, 420)
  $ch = $co.Chart
  $ch.ChartType = 74
  while ($ch.SeriesCollection().Count -gt 0) { $ch.SeriesCollection(1).Delete() }
  $s = $ch.SeriesCollection().NewSeries()
  $s.Name = 'Carbon-14'
  $s.XValues = $ws.Range('D2:D14')
  $s.Values = $ws.Range('E2:E14')
  $s.Format.Line.Weight = 3
  $s.MarkerStyle = 8
  $s.MarkerSize = 8
  $ch.Axes(1).MinimumScale = 0
  $ch.Axes(1).MaximumScale = 30000
  $ch.Axes(1).MajorUnit = 5730
  $ch.Axes(1).HasMajorGridlines = $true
  $ch.Axes(2).MinimumScale = 0
  $ch.Axes(2).MaximumScale = 1000
  $ch.Axes(2).MajorUnit = 250
  $ch.HasTitle = $true
  $ch.ChartTitle.Text = 'Radioactive decay of carbon-14 (half-life 5730 years)'
  $ch.ChartTitle.Format.TextFrame2.TextRange.Font.Size = 16
  $ch.Axes(1).HasTitle = $true
  $ch.Axes(1).AxisTitle.Text = 'Time t (years)'
  $ch.Axes(2).HasTitle = $true
  $ch.Axes(2).AxisTitle.Text = 'Remaining nuclei N(t)'
  $ch.Axes(1).TickLabels.Font.Size = 14
  $ch.Axes(2).TickLabels.Font.Size = 14
  $ch.Axes(1).AxisTitle.Font.Size = 15
  $ch.Axes(2).AxisTitle.Font.Size = 15
  $ch.Axes(1).TickLabels.NumberFormat = '0'
  $ch.Axes(2).TickLabels.NumberFormat = '0'
  $ch.HasLegend = $false
  $ch.Export((Join-Path $dir 'grafico.png')) | Out-Null
  $rows = foreach ($r in 1..14) { (1..5 | ForEach-Object { $ws.Cells.Item($r, $_).Formula.Replace([string][char]10, "\n") }) -join "`t" }
  [IO.File]::WriteAllLines((Join-Path $dir 'formulas.tsv'), $rows, (New-Object Text.UTF8Encoding $false))
  "lambda=" + $ws.Range('B4').Value2
  foreach ($r in 2..14) { "t=" + $ws.Range("D$r").Value2 + " N=" + $ws.Range("E$r").Value2 }
  $tmp = Join-Path $env:TEMP 'radioactive_decay.xlsx'
  $wb.SaveAs($tmp, 51)
  $wb.Close($false)
  Copy-Item $tmp (Join-Path $dir 'radioactive_decay.xlsx') -Force
  Remove-Item $tmp
} finally {
  $xl.DecimalSeparator = $oldDec
  $xl.ThousandsSeparator = $oldTho
  $xl.UseSystemSeparators = $oldSys
  "restored sys=" + $xl.UseSystemSeparators + " (original " + $oldSys + ")"
  $xl.Quit()
  $s = $ch = $co = $ws = $wb = $null
  [GC]::Collect()
  [GC]::WaitForPendingFinalizers()
  [void][Runtime.InteropServices.Marshal]::ReleaseComObject($xl)
  $xl = $null
  [GC]::Collect()
  [GC]::WaitForPendingFinalizers()
}
