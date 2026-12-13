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
  $ws.Name = 'Kirchhoff'
  $head = 'Equation','I1','I2','I3','RHS (V)','','Branch','I (A)'
  for ($c = 0; $c -lt 8; $c++) { $ws.Cells.Item(1, $c + 1).Value2 = $head[$c] }
  $ws.Range('A2').Value2 = 'KCL node'
  $ws.Range('A3').Value2 = 'KVL loop 1'
  $ws.Range('A4').Value2 = 'KVL loop 2'
  $coef = @(@(1, -1, -1, 0), @(2, 4, 0, 12), @(0, 4, -6, 3))
  for ($r = 0; $r -lt 3; $r++) { for ($c = 0; $c -lt 4; $c++) { $ws.Cells.Item($r + 2, $c + 2).Value2 = [double]$coef[$r][$c] } }
  $ws.Range('G2').Value2 = 'I1'
  $ws.Range('G3').Value2 = 'I2'
  $ws.Range('G4').Value2 = 'I3'
  for ($k = 1; $k -le 3; $k++) { $ws.Range("H$($k + 1)").Formula = "=INDEX(MMULT(MINVERSE(`$B`$2:`$D`$4),`$E`$2:`$E`$4),$k)" }
  $ws.Range('H2:H4').NumberFormat = '0.000'
  $ws.Range('A1:H1').Font.Bold = $true
  $co = $ws.ChartObjects().Add(0, 0, 640, 420)
  $ch = $co.Chart
  $ch.ChartType = 51
  while ($ch.SeriesCollection().Count -gt 0) { $ch.SeriesCollection(1).Delete() }
  $s = $ch.SeriesCollection().NewSeries()
  $s.Name = 'Branch current'
  $s.XValues = $ws.Range('G2:G4')
  $s.Values = $ws.Range('H2:H4')
  $s.HasDataLabels = $true
  $s.DataLabels().NumberFormat = '0.000 "A"'
  $s.DataLabels().Font.Size = 16
  $ch.ChartGroups(1).GapWidth = 80
  $ch.Axes(2).MinimumScale = 0
  $ch.Axes(2).MaximumScale = 3
  $ch.Axes(2).MajorUnit = 0.5
  $ch.Axes(2).TickLabels.NumberFormat = '0.0'
  $ch.HasTitle = $true
  $ch.ChartTitle.Text = "Branch currents from Kirchhoff's laws"
  $ch.ChartTitle.Format.TextFrame2.TextRange.Font.Size = 16
  $ch.Axes(1).HasTitle = $true
  $ch.Axes(1).AxisTitle.Text = 'Branch'
  $ch.Axes(2).HasTitle = $true
  $ch.Axes(2).AxisTitle.Text = 'Current (A)'
  $ch.Axes(1).TickLabels.Font.Size = 14
  $ch.Axes(2).TickLabels.Font.Size = 14
  $ch.Axes(1).AxisTitle.Font.Size = 15
  $ch.Axes(2).AxisTitle.Font.Size = 15
  $ch.HasLegend = $false
  $ch.Export((Join-Path $dir 'grafico.png')) | Out-Null
  $rows = foreach ($r in 1..4) {
    (1..8 | ForEach-Object {
      $cell = $ws.Cells.Item($r, $_)
      [string]$cell.Formula
    }) -join "`t"
  }
  [IO.File]::WriteAllLines((Join-Path $dir 'formulas.tsv'), $rows, (New-Object Text.UTF8Encoding $false))
  foreach ($r in 2..4) { $ws.Range("G$r").Value2 + "=" + $ws.Range("H$r").Value2 }
  $tmp = Join-Path $env:TEMP 'kirchhoff_circuit.xlsx'
  $wb.SaveAs($tmp, 51)
  $wb.Close($false)
  Copy-Item $tmp (Join-Path $dir 'kirchhoff_circuit.xlsx') -Force
  Remove-Item $tmp
} finally {
  $xl.DecimalSeparator = $oldDec
  $xl.ThousandsSeparator = $oldTho
  $xl.UseSystemSeparators = $oldSys
  "restored sys=" + $xl.UseSystemSeparators + " (original " + $oldSys + ")"
  $xl.Quit()
  $cell = $s = $ch = $co = $ws = $wb = $null
  [GC]::Collect()
  [GC]::WaitForPendingFinalizers()
  [void][Runtime.InteropServices.Marshal]::ReleaseComObject($xl)
  $xl = $null
  [GC]::Collect()
  [GC]::WaitForPendingFinalizers()
}
