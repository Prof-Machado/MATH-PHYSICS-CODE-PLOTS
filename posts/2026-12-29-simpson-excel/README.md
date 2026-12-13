# Numerical integration with Simpson's rule

*[LinkedIn](https://www.linkedin.com/in/profmachado/) post · 2026-12-29 · Excel*

Numerical integration calculation in Excel. The formula 'MAP(n, LAMBDA(n, LET(...)))' applies Simpson's rule to the integral of exp(-x²) for several n and compares it with the exact value.

![grafico](grafico.png)

## How to run

Open `simpson_rule.xlsx` in Excel. Every formula is also listed in [formulas.tsv](formulas.tsv); [build.ps1](build.ps1) rebuilds the workbook from it on Windows.

## Code

![code](codigo.png)

Source: [simpson_rule.xlsx](simpson_rule.xlsx)
