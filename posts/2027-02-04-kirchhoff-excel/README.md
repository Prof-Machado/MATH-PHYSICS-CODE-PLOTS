# Kirchhoff circuit solved as a linear system

*[LinkedIn](https://www.linkedin.com/in/profmachado/) post · 2027-02-04 · Excel*

Kirchhoff circuit calculation in Excel. The formula 'MMULT(MINVERSE(A),b)' solves the node and loop equations and returns the three branch currents.

![grafico](grafico.png)

## How to run

Open `kirchhoff_circuit.xlsx` in Excel. Every formula is also listed in [formulas.tsv](formulas.tsv); [build.ps1](build.ps1) rebuilds the workbook from it on Windows.

## Code

![code](codigo.png)

Source: [kirchhoff_circuit.xlsx](kirchhoff_circuit.xlsx)
