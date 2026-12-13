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
  $ws.Name = 'Normal'
  $labels = 'Name','mu (cm)','sd (cm)','a (cm)','b (cm)','P(a<X<b)'
  for ($i = 0; $i -lt 6; $i++) { $ws.Range("A$($i + 1)").Value2 = $labels[$i] }
  $ws.Range('B1').Value2 = 'Value'
  $ws.Range('B2').Value2 = 170
  $ws.Range('B3').Value2 = 10
  $ws.Range('B4').Value2 = 160
  $ws.Range('B5').Value2 = 185
  [void]$wb.Names.Add('mu', '=Normal!$B$2')
  [void]$wb.Names.Add('sd', '=Normal!$B$3')
  [void]$wb.Names.Add('a', '=Normal!$B$4')
  [void]$wb.Names.Add('b', '=Normal!$B$5')
  $lf = [char]10
  $ws.Range('B6').Formula = '=NORM.DIST(b,mu,sd,TRUE)' + $lf + '-NORM.DIST(a,mu,sd,TRUE)'
  $ws.Range('B6').NumberFormat = '0.0000'
  $ws.Range('C1').Value2 = 'x (cm)'
  $ws.Range('D1').Value2 = 'Density'
  $ws.Range('E1').Value2 = 'Shaded'
  for ($i = 0; $i -le 80; $i++) { $ws.Range("C$($i + 2)").Value2 = [double](130 + $i) }
  $ws.Range('D2:D82').Formula = '=NORM.DIST(C2,mu,sd,FALSE)'
  $ws.Range('E2:E82').Formula = '=IF(AND(C2>=a,C2<=b),D2,0)'
  $ws.Range('D2:E82').NumberFormat = '0.00000'
  $ws.Range('A1:E1').Font.Bold = $true
  $p = $ws.Range('B6').Value2
  $co = $ws.ChartObjects().Add(0, 0, 640, 420)
  $ch = $co.Chart
  $ch.ChartType = 4
  while ($ch.SeriesCollection().Count -gt 0) { $ch.SeriesCollection(1).Delete() }
  $s2 = $ch.SeriesCollection().NewSeries()
  $s2.Name = 'P(160 < X < 185)'
  $s2.XValues = $ws.Range('C2:C82')
  $s2.Values = $ws.Range('E2:E82')
  $s2.ChartType = 1
  $s2.Format.Fill.ForeColor.RGB = 0xF0C89B
  $s2.Format.Line.Visible = 0
  $s1 = $ch.SeriesCollection().NewSeries()
  $s1.Name = 'Density, mean 170 cm, SD 10 cm'
  $s1.XValues = $ws.Range('C2:C82')
  $s1.Values = $ws.Range('D2:D82')
  $s1.ChartType = 4
  $s1.Format.Line.Weight = 3
  $s1.Format.Line.ForeColor.RGB = 0x9E4F1F
  $ch.Axes(1).TickLabelSpacing = 10
  $ch.Axes(1).TickMarkSpacing = 10
  $ch.Axes(2).MinimumScale = 0
  $ch.Axes(2).MaximumScale = 0.05
  $ch.Axes(2).MajorUnit = 0.01
  $ch.Axes(2).TickLabels.NumberFormat = '0.00'
  $ch.HasTitle = $true
  $ch.ChartTitle.Text = 'Normal distribution: P(160 < X < 185) = ' + $p.ToString('0.0000', [Globalization.CultureInfo]::InvariantCulture)
  $ch.ChartTitle.Format.TextFrame2.TextRange.Font.Size = 16
  $ch.Axes(1).HasTitle = $true
  $ch.Axes(1).AxisTitle.Text = 'Height x (cm)'
  $ch.Axes(2).HasTitle = $true
  $ch.Axes(2).AxisTitle.Text = 'Probability density (1/cm)'
  $ch.Axes(1).TickLabels.Font.Size = 14
  $ch.Axes(2).TickLabels.Font.Size = 14
  $ch.Axes(1).AxisTitle.Font.Size = 15
  $ch.Axes(2).AxisTitle.Font.Size = 15
  $ch.HasLegend = $true
  $ch.Legend.Position = -4107
  $ch.Legend.Font.Size = 14
  $ch.Export((Join-Path $dir 'grafico.png')) | Out-Null
  $rows = foreach ($r in 1..8) { (1..5 | ForEach-Object { ([string]$ws.Cells.Item($r, $_).Formula).Replace([string][char]10, "\n") }) -join "`t" }
  [IO.File]::WriteAllLines((Join-Path $dir 'formulas.tsv'), $rows, (New-Object Text.UTF8Encoding $false))
  "P=" + $p
  foreach ($r in 2, 12, 32, 42, 57, 82) { "x=" + $ws.Range("C$r").Value2 + " pdf=" + $ws.Range("D$r").Value2 + " shaded=" + $ws.Range("E$r").Value2 }
  $tmp = Join-Path $env:TEMP 'normal_distribution.xlsx'
  $wb.SaveAs($tmp, 51)
  $wb.Close($false)
  Copy-Item $tmp (Join-Path $dir 'normal_distribution.xlsx') -Force
  Remove-Item $tmp
} finally {
  $xl.DecimalSeparator = $oldDec
  $xl.ThousandsSeparator = $oldTho
  $xl.UseSystemSeparators = $oldSys
  "restored sys=" + $xl.UseSystemSeparators + " (original " + $oldSys + ")"
  $xl.Quit()
  $s1 = $s2 = $ch = $co = $ws = $wb = $null
  [GC]::Collect()
  [GC]::WaitForPendingFinalizers()
  [void][Runtime.InteropServices.Marshal]::ReleaseComObject($xl)
  $xl = $null
  [GC]::Collect()
  [GC]::WaitForPendingFinalizers()
}
