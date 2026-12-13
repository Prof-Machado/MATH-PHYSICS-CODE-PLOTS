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
  $ws.Name = 'Regression'
  $ws.Range('A1').Value2 = 'Extension (m)'
  $ws.Range('B1').Value2 = 'Force (N)'
  $ws.Range('C1').Value2 = 'Fit (N)'
  $ws.Range('E1').Value2 = 'Slope (N/m)'
  $ws.Range('F1').Value2 = 'Intercept (N)'
  $ws.Range('G1').Value2 = 'R²'
  $x = 0.01,0.02,0.03,0.04,0.05,0.06,0.07,0.08
  $y = 0.26,0.49,0.77,1.01,1.24,1.52,1.74,2.01
  for ($i = 0; $i -lt 8; $i++) {
    $r = $i + 2
    $ws.Range("A$r").Value2 = $x[$i]
    $ws.Range("B$r").Value2 = $y[$i]
    $ws.Range("C$r").Formula2 = '=$E$2*A' + $r + '+$F$2'
  }
  $ws.Range('E2').Formula2 = '=LINEST(B2:B9,A2:A9)'
  $ws.Range('G2').Formula2 = '=RSQ(B2:B9,A2:A9)'
  $ws.Range('C2:C9').NumberFormat = '0.000'
  $ws.Range('E2:F2').NumberFormat = '0.000'
  $ws.Range('G2').NumberFormat = '0.0000'
  $ws.Range('A1:G1').Font.Bold = $true
  $ws.Columns('A:G').AutoFit() | Out-Null
  $co = $ws.ChartObjects().Add(0, 0, 640, 420)
  $ch = $co.Chart
  $ch.ChartType = -4169
  while ($ch.SeriesCollection().Count -gt 0) { $ch.SeriesCollection(1).Delete() }
  $s1 = $ch.SeriesCollection().NewSeries()
  $s1.Name = 'Measured'
  $s1.XValues = $ws.Range('A2:A9')
  $s1.Values = $ws.Range('B2:B9')
  $s1.MarkerSize = 8
  $s2 = $ch.SeriesCollection().NewSeries()
  $s2.Name = 'Linear fit'
  $s2.XValues = $ws.Range('A2:A9')
  $s2.Values = $ws.Range('C2:C9')
  $s2.ChartType = 74
  $s2.MarkerStyle = -4142
  $ch.HasTitle = $true
  $ch.ChartTitle.Text = "Linear regression (Hooke's law)"
  $ch.Axes(1).HasTitle = $true
  $ch.Axes(1).AxisTitle.Text = 'Extension (m)'
  $ch.Axes(2).HasTitle = $true
  $ch.Axes(2).AxisTitle.Text = 'Force (N)'
  $ch.HasLegend = $true
  $ch.Legend.Position = -4107
  $ch.ChartArea.Format.TextFrame2.TextRange.Font.Size = 14
  $ch.ChartTitle.Format.TextFrame2.TextRange.Font.Size = 18
  $ch.Axes(1).TickLabels.Font.Size = 14
  $ch.Axes(2).TickLabels.Font.Size = 14
  $ch.Axes(1).AxisTitle.Font.Size = 15
  $ch.Axes(2).AxisTitle.Font.Size = 15
  $ch.Legend.Font.Size = 14
  $ch.Axes(1).TickLabels.NumberFormat = '0.00'
  $ch.Axes(2).TickLabels.NumberFormat = '0.0'
  $ch.Export((Join-Path $dir 'grafico.png')) | Out-Null
  $rows = foreach ($r in 1..9) { (1..7 | ForEach-Object { $ws.Cells.Item($r, $_).Formula2 }) -join "`t" }
  [IO.File]::WriteAllLines((Join-Path $dir 'formulas.tsv'), $rows, (New-Object Text.UTF8Encoding $false))
  "E2=" + $ws.Range('E2').Value2 + " F2=" + $ws.Range('F2').Value2 + " G2=" + $ws.Range('G2').Value2
  $tmp = Join-Path $env:TEMP 'linear_regression.xlsx'
  $wb.SaveAs($tmp, 51)
  $wb.Close($false)
  Copy-Item $tmp (Join-Path $dir 'linear_regression.xlsx') -Force
  Remove-Item $tmp
} finally {
  $xl.DecimalSeparator = $oldDec
  $xl.ThousandsSeparator = $oldTho
  $xl.UseSystemSeparators = $oldSys
  $xl.Quit()
  [void][Runtime.InteropServices.Marshal]::ReleaseComObject($xl)
}
