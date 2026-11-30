# Uso: .\Medir-Parado.ps1 -Padrao 'L16a-*'
# Mede a janela "parado no ponto fixo": do primeiro quadro em jogo com fps>=9 até o fim.
param([Parameter(Mandatory = $true)][string]$Padrao)
$t = (Get-ChildItem D:\Jogos\VIctory-tools\testes-ram -Directory -Filter $Padrao | Select-Object -Last 1).FullName
$c = @(Import-Csv "$t\monitor.csv" | Where-Object { $_.titulo -match '(\d+) fps ([\d.]+) ms/frame (\d+) draws' -and [int]$Matches[3] -gt 1500 })
$ini = $null
for ($i = 0; $i -lt $c.Count; $i++) { $null = $c[$i].titulo -match '(\d+) fps'; if ([int]$Matches[1] -ge 9 -and $i -gt 5) { $ini = $i; break } }
$w = $c[$ini..($c.Count - 1)]
$f = @(); $ms = @(); $dr = @()
foreach ($x in $w) { $null = $x.titulo -match '(\d+) fps ([\d.]+) ms/frame (\d+) draws'; $f += [int]$Matches[1]; $ms += [double]$Matches[2]; $dr += [int]$Matches[3] }
$sf = $f | Sort-Object; $sd = $dr | Sort-Object
$usd = [Math]::Round((($ms | Measure-Object -Sum).Sum * 1000) / (($dr | Measure-Object -Sum).Sum), 1)
"{0}: janela {1}s, fps mediana {2} media {3:N1} | draws mediana {4} | us por draw {5} | ms/quadro media {6:N1}" -f (Split-Path $t -Leaf), ($w.Count * 4), $sf[[int]($sf.Count / 2)], ($f | Measure-Object -Average).Average, $sd[[int]($sd.Count / 2)], $usd, ($ms | Measure-Object -Average).Average
$l = (Get-ChildItem "$t\logs\*.log").FullName
$b = @(); foreach ($q in (Select-String -Path $l -Pattern 'list calls by method' | Select-Object -Last 25)) { if ($q.Line -match 'bind\.tables (\d+)/frame ([\d.]+) us') { $b += [double]$Matches[2] } }
if ($b.Count) { "   bind.tables us/chamada (ultimas 25 linhas) media {0:N1}" -f ($b | Measure-Object -Average).Average }
