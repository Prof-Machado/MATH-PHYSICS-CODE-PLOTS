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
  $ws.Name = 'Simpson'
  $ws.Range('A1').Value2 = 'n'
  $ws.Range('B1').Value2 = 'Simpson'
  $ws.Range('C1').Value2 = 'Exact'
  $ws.Range('D1').Value2 = 'Error'
  $ws.Range('F1').Value2 = 'a'
  $ws.Range('G1').Value2 = 0
  $ws.Range('F2').Value2 = 'b'
  $ws.Range('G2').Value2 = 2
  $ns = 2,4,8,16,32,64
  for ($i = 0; $i -lt 6; $i++) { $ws.Range("A$($i + 2)").Value2 = $ns[$i] }
  $lf = [char]10
  $ws.Range('B2').Formula2 = '=MAP(A2:A7,LAMBDA(n,LET(' + $lf + '  h,(G2-G1)/n,' + $lf + '  k,SEQUENCE(n+1)-1,' + $lf + '  x,G1+k*h,' + $lf + '  w,IF((k=0)+(k=n),1,IF(ISODD(k),4,2)),' + $lf + '  h/3*SUM(w*EXP(-(x^2))))))'
  $ws.Range('C2').Formula2 = '=SQRT(PI())/2*ERF(G2)'
  $ws.Range('D2').Formula2 = '=ABS(B2:B7-C2)'
  $ws.Range('B2:C7').NumberFormat = '0.0000000000'
  $ws.Range('D2:D7').NumberFormat = '0.00E+00'
  $ws.Range('A1:G1').Font.Bold = $true
  $co = $ws.ChartObjects().Add(0, 0, 640, 420)
  $ch = $co.Chart
  $ch.ChartType = 74
  while ($ch.SeriesCollection().Count -gt 0) { $ch.SeriesCollection(1).Delete() }
  $s = $ch.SeriesCollection().NewSeries()
  $s.Name = 'Simpson error'
  $s.XValues = $ws.Range('A2:A7')
  $s.Values = $ws.Range('D2:D7')
  $s.MarkerStyle = 8
  $s.MarkerSize = 8
  $ch.Axes(1).ScaleType = -4133
  $ch.Axes(1).LogBase = 2
  $ch.Axes(2).ScaleType = -4133
  $ch.Axes(2).MinimumScale = 1e-9
  $ch.Axes(2).MaximumScale = 1
  $ch.Axes(2).Crosses = 4
  $ch.Axes(1).MinimumScale = 1
  $ch.Axes(1).MaximumScale = 128
  $ch.HasTitle = $true
  $ch.ChartTitle.Text = "Simpson's rule error, integral of exp(-x²) on [0, 2]"
  $ch.ChartTitle.Format.TextFrame2.TextRange.Font.Size = 16
  $ch.Axes(1).HasTitle = $true
  $ch.Axes(1).AxisTitle.Text = 'Number of intervals n'
  $ch.Axes(2).HasTitle = $true
  $ch.Axes(2).AxisTitle.Text = 'Absolute error'
  $ch.Axes(1).TickLabels.Font.Size = 14
  $ch.Axes(2).TickLabels.Font.Size = 14
  $ch.Axes(1).AxisTitle.Font.Size = 15
  $ch.Axes(2).AxisTitle.Font.Size = 15
  $ch.Axes(2).TickLabels.NumberFormat = '0E+0'
  $ch.HasLegend = $false
  $ch.Export((Join-Path $dir 'grafico.png')) | Out-Null
  $rows = foreach ($r in 1..7) { (1..7 | ForEach-Object { $ws.Cells.Item($r, $_).Formula2.Replace([string][char]10, "\n") }) -join "`t" }
  [IO.File]::WriteAllLines((Join-Path $dir 'formulas.tsv'), $rows, (New-Object Text.UTF8Encoding $false))
  foreach ($r in 2..7) { "n=" + $ws.Range("A$r").Value2 + " S=" + $ws.Range("B$r").Value2 + " err=" + $ws.Range("D$r").Value2 }
  $tmp = Join-Path $env:TEMP 'simpson_rule.xlsx'
  $wb.SaveAs($tmp, 51)
  $wb.Close($false)
  Copy-Item $tmp (Join-Path $dir 'simpson_rule.xlsx') -Force
  Remove-Item $tmp
} finally {
  $xl.DecimalSeparator = $oldDec
  $xl.ThousandsSeparator = $oldTho
  $xl.UseSystemSeparators = $oldSys
  $xl.Quit()
  [void][Runtime.InteropServices.Marshal]::ReleaseComObject($xl)
}
