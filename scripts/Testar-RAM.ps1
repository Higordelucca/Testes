<#
.SYNOPSIS
  Teste de RAM do VIctory-NVIDIA com perfil separado, saves copiados e medição A/B.

.DESCRIPTION
  - Recusa iniciar se outro victory.exe estiver aberto (evita disputar os 16 GiB com o Codex).
  - Cria D:\Jogos\VIctory-tools\testes-ram\<rotulo>-<data>\ como VICTORY_HOME:
    victory-settings.txt próprio (cópia do perfil compartilhado + overrides deste teste),
    data\ copiado do perfil compartilhado (os saves originais não são tocados).
  - Amostra a cada N s: RAM residente, privada comprometida, RAM livre, commit do sistema,
    paginação (todos os arquivos), page-ins, VRAM dedicada/compartilhada, FPS base/apresentado.
  - Dirige o jogo por um roteiro de teclas (VICTORY_KEYS_FILE) com marcos nomeados.
  - No fim gera resumo.txt com picos e os valores em cada marco "estavel-*" (detecção de vazamento).

  Roteiro: uma linha por passo, "<espera_s>|<linha de tecla>|<marco opcional>".
  Linha de tecla vazia só grava o marco. Ex.:
     20|Enter 1.2|titulo
     60|Enter 8|pular-abertura
     90||estavel-1
#>
param(
    [Parameter(Mandatory = $true)][string]$Rotulo,
    [Parameter(Mandatory = $true)][string]$Exe,
    [Parameter(Mandatory = $true)][string]$Roteiro,
    [string[]]$Override = @(),
    [int]$IntervaloSegundos = 3,
    [int]$DuracaoMaxSegundos = 1500,
    [int]$RamLivreMinimaMiB = 9000,
    # Monta shaders/pipelines do exe antes do jogo (cache do driver é por exe; sem isso a cena compila em jogo).
    [switch]$Preload,
    [int]$PreloadJobs = 6,
    # Pasta do jogo (o jogo foi copiado para o SSD E: em 2026-11-29).
    [string]$Jogo = 'E:\Jogos\game'
)

$ErrorActionPreference = 'Stop'
# Via "powershell -File", -Override 'A=1','B=2' chega como uma string "A=1,B=2": separa antes de cada VICTORY_.
$Override = @($Override | ForEach-Object { $_ -split ',(?=VICTORY_)' } | Where-Object { $_ })
$jogo = $Jogo
$perfil = Join-Path $jogo 'VIctory-NVIDIA-data'
$base = 'D:\Jogos\VIctory-tools\testes-ram'

# 1. Coordenação: nenhuma outra instância do jogo.
$outros = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^victory' })
if ($outros.Count -gt 0) {
    $lista = ($outros | ForEach-Object { "$($_.Name) pid=$($_.Id) $($_.Path)" }) -join '; '
    throw "Outra instância aberta ($lista). Combine o horário com o Codex antes de testar."
}
$os = Get-CimInstance Win32_OperatingSystem
$livre = [int]($os.FreePhysicalMemory / 1024)
if ($livre -lt $RamLivreMinimaMiB) {
    throw "Só $livre MiB livres (mínimo $RamLivreMinimaMiB). Feche programas antes do teste para A/B comparável."
}
if (-not (Test-Path $Exe)) { throw "Executável não encontrado: $Exe" }
if (-not (Test-Path $Roteiro)) { throw "Roteiro não encontrado: $Roteiro" }

# 2. Pasta do teste e perfil separado.
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$dir = Join-Path $base "$Rotulo-$stamp"
New-Item -ItemType Directory -Force -Path $dir, (Join-Path $dir 'logs') | Out-Null
robocopy (Join-Path $perfil 'data') (Join-Path $dir 'data') /E /NFL /NDL /NJH /NJS /NP | Out-Null
if ($LASTEXITCODE -ge 8) { throw "Falha ao copiar os saves (robocopy $LASTEXITCODE)" }

$settings = Get-Content -LiteralPath (Join-Path $perfil 'victory-settings.txt')
$chaves = @{}
foreach ($o in $Override) { $k = $o.Split('=', 2)[0]; $chaves[$k] = $o }
$settings = $settings | Where-Object { $k = $_.Split('=', 2)[0]; -not $chaves.ContainsKey($k) }
$settings += '', '# overrides deste teste'
$settings += $Override
Set-Content -LiteralPath (Join-Path $dir 'victory-settings.txt') -Value $settings -Encoding ascii

$keys = Join-Path $dir 'keys.txt'
$marcos = Join-Path $dir 'marcos.txt'
$csv = Join-Path $dir 'monitor.csv'
New-Item -ItemType File -Force -Path $keys, $marcos | Out-Null

# Ambiente antes do teste, para comparar condições entre A e B.
$amb = Join-Path $dir 'ambiente.txt'
"exe=$Exe`r`nexe_mtime=$((Get-Item $Exe).LastWriteTime.ToString('o'))`r`nram_livre_mib=$livre" | Set-Content $amb
Get-CimInstance Win32_PageFileUsage | Format-Table Name, AllocatedBaseSize, CurrentUsage | Out-String | Add-Content $amb
Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 20 Name, Id,
    @{n = 'WS_MiB'; e = { [int]($_.WorkingSet64 / 1MB) } }, @{n = 'Priv_MiB'; e = { [int]($_.PrivateMemorySize64 / 1MB) } } |
    Format-Table -AutoSize | Out-String | Add-Content $amb

# 3. Início: VICTORY_HOME aponta para o teste; cache compartilhado (pipelines já aquecidos).
$env:VICTORY_HOME = $dir
$env:VICTORY_CACHE_DIR = Join-Path $perfil 'cache'
if ($Preload) {
    $t0 = Get-Date
    & $Exe preload $jogo --jobs $PreloadJobs *> (Join-Path $dir 'preload.log')
    "preload_exit=$LASTEXITCODE preload_min=$([Math]::Round(((Get-Date) - $t0).TotalMinutes, 1))" | Add-Content $amb
}
$sets = @(
    "VICTORY_KEYS_FILE=$keys",
    'VICTORY_WARMUP_RESTART=0',
    'VICTORY_LOG=info,victory_gpu::pipeline=warn,victory_gpu::pipeline::make=info,victory_gpu::pipeline::library=info',
    "VICTORY_STREAMLINE_DIR=$(Join-Path $perfil 'nvidia-sdk\Streamline\bin\x64')",
    "VICTORY_FIDELITYFX_DIR=$(Join-Path $perfil 'amd-fidelityfx')"
)
$argumentos = @('play', "`"$(Join-Path $jogo 'game_scarlett_master.exe')`"")
foreach ($s in $sets) { $argumentos += '--set'; $argumentos += "`"$s`"" }
$inicio = Get-Date
$lancador = Start-Process -FilePath $Exe -ArgumentList $argumentos -PassThru -WindowStyle Minimized

# O jogo pode ser um processo filho do lançador: espera a janela "Americas".
$alvo = $null
for ($i = 0; $i -lt 300 -and -not $alvo; $i++) {
    Start-Sleep -Seconds 1
    $alvo = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^victory' -and $_.StartTime -ge $inicio.AddSeconds(-2) -and $_.MainWindowTitle -match 'Americas' } | Select-Object -First 1
}
if (-not $alvo) { $alvo = $lancador }
# O lançador abre minimizado e a janela do jogo herda isso (fica em -32000,-32000): maximiza a do jogo.
if ($alvo -and $alvo.MainWindowHandle -and $alvo.MainWindowHandle -ne [IntPtr]::Zero) {
    Add-Type -Namespace TesteRam -Name Janela -MemberDefinition '[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);'
    [TesteRam.Janela]::ShowWindow($alvo.MainWindowHandle, 9) | Out-Null
    [TesteRam.Janela]::ShowWindow($alvo.MainWindowHandle, 3) | Out-Null
}
$alvo.Id | Set-Content (Join-Path $dir 'pid.txt')

# 4. Amostragem em segundo plano.
$monitor = Start-Job -ArgumentList $alvo.Id, $csv, $IntervaloSegundos, $DuracaoMaxSegundos -ScriptBlock {
    param($procId, $saida, $intervalo, $duracao)
    $fim = (Get-Date).AddSeconds($duracao)
    $mib = { param($b) if ($null -ne $b) { [Math]::Round($b / 1MB, 1) } }
    while ((Get-Date) -lt $fim) {
        $p = Get-Process -Id $procId -ErrorAction SilentlyContinue
        if (-not $p) { break }
        $mem = Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory
        $gpu = @(Get-CimInstance Win32_PerfFormattedData_GPUPerformanceCounters_GPUProcessMemory -Filter "Name LIKE 'pid_${procId}_%'" -ErrorAction SilentlyContinue)
        $pf = @(Get-CimInstance Win32_PageFileUsage)
        # Leitura por disco (D: HDD do jogo; C:/E: SSD com pagefile; E: também espelho) e I/O de arquivo do processo
        # (não conta paginação): separa travada por paginação de travada por leitura do HDD.
        $disco = @{}
        Get-CimInstance Win32_PerfFormattedData_PerfDisk_PhysicalDisk | ForEach-Object {
            if ($_.Name -match '([A-Z]):') { $disco[$Matches[1]] = [Math]::Round($_.DiskReadBytesPersec / 1MB, 1) }
        }
        $pp = Get-CimInstance Win32_PerfFormattedData_PerfProc_Process -Filter "IDProcess = $procId" -ErrorAction SilentlyContinue
        $ioRead = $null; $faltas = $null
        if ($pp) { $ioRead = [Math]::Round($pp.IOReadBytesPersec / 1MB, 1); $faltas = $pp.PageFaultsPersec }
        $t = $p.MainWindowTitle
        $fps = if ($t -match '\| \S+ (\d+) fps') { [int]$Matches[1] } else { $null }
        $fg = if ($t -match 'frame gen (\d+) fps') { [int]$Matches[1] } else { $null }
        [pscustomobject][ordered]@{
            utc                  = [DateTime]::UtcNow.ToString('o')
            working_set_mib      = & $mib $p.WorkingSet64
            private_commit_mib   = & $mib $p.PrivateMemorySize64
            available_ram_mib    = $mem.AvailableMBytes
            system_commit_mib    = & $mib $mem.CommittedBytes
            commit_limit_mib     = & $mib $mem.CommitLimit
            pagefile_total_mib   = ($pf | Measure-Object CurrentUsage -Sum).Sum
            pages_in_per_sec     = $mem.PagesInputPersec
            page_reads_per_sec   = $mem.PageReadsPersec
            disk_read_c_mibs     = $disco['C']
            disk_read_d_mibs     = $disco['D']
            disk_read_e_mibs     = $disco['E']
            proc_io_read_mibs    = $ioRead
            proc_faults_per_sec  = $faltas
            vram_dedicated_mib   = & $mib ($gpu | Measure-Object DedicatedUsage -Sum).Sum
            vram_shared_mib      = & $mib ($gpu | Measure-Object SharedUsage -Sum).Sum
            fps_base             = $fps
            fps_apresentado      = $fg
            titulo               = $t
        } | Export-Csv -LiteralPath $saida -NoTypeInformation -Append -Encoding UTF8
        Start-Sleep -Seconds $intervalo
    }
}

# 5. Roteiro de teclas e marcos.
function Write-Marco([string]$nome) { "$([DateTime]::UtcNow.ToString('o'))`t$nome" | Add-Content -LiteralPath $marcos }
Write-Marco 'inicio'
foreach ($linha in Get-Content -LiteralPath $Roteiro) {
    if ($linha -match '^\s*(#|$)') { continue }
    $partes = $linha.Split('|')
    Start-Sleep -Seconds ([double]$partes[0])
    if (-not (Get-Process -Id $alvo.Id -ErrorAction SilentlyContinue)) { Write-Marco 'processo-encerrou'; break }
    # Arquivo "pausa" na pasta do teste: o roteiro segue o tempo e os marcos, mas não aperta teclas.
    $pausado = Test-Path -LiteralPath (Join-Path $dir 'pausa')
    if (-not $pausado -and $partes.Count -gt 1 -and $partes[1].Trim()) {
        # O jogo lê keys.txt a cada 50 ms: a escrita pode colidir com a leitura; tenta de novo.
        for ($tentativa = 0; $tentativa -lt 20; $tentativa++) {
            try { $partes[1].Trim() | Add-Content -LiteralPath $keys -ErrorAction Stop; break } catch { Start-Sleep -Milliseconds 100 }
        }
    }
    if ($partes.Count -gt 2 -and $partes[2].Trim()) { Write-Marco $partes[2].Trim() }
}
Write-Marco 'fim-roteiro'

# 6. Encerra a instância deste teste (só a dele) e espera a amostragem.
# Só os processos deste teste (o alvo e o lançador): outro teste aberto depois não é tocado.
@($alvo.Id, $lancador.Id) | Where-Object { $_ } | Sort-Object -Unique | ForEach-Object { Get-Process -Id $_ -ErrorAction SilentlyContinue } | Where-Object { $_.Name -match '^victory' } | Stop-Process -Force
Wait-Job $monitor -Timeout 30 | Out-Null
Remove-Job $monitor -Force

# 7. Resumo: picos e valores estáveis em cada marco "estavel-*" (mediana dos 30 s anteriores).
$cult = [Globalization.CultureInfo]::InvariantCulture
$linhas = @(Import-Csv -LiteralPath $csv)
function Get-Num($r, $k) { $v = "$($r.$k)".Replace(',', '.'); if ($v) { [double]::Parse($v, $cult) } else { $null } }
function Get-Mediana($xs) { $s = @($xs | Where-Object { $null -ne $_ } | Sort-Object); if ($s.Count) { $s[[int][Math]::Floor($s.Count / 2)] } }
$res = New-Object System.Collections.Generic.List[string]
$res.Add("teste=$Rotulo amostras=$($linhas.Count) exe=$Exe")
$res.Add("overrides=$($Override -join ' ')")
foreach ($k in 'working_set_mib', 'private_commit_mib', 'system_commit_mib', 'pagefile_total_mib', 'pages_in_per_sec', 'vram_dedicated_mib', 'vram_shared_mib') {
    $res.Add(("pico {0} = {1}" -f $k, (($linhas | ForEach-Object { Get-Num $_ $k } | Measure-Object -Maximum).Maximum)))
}
$res.Add(("minimo available_ram_mib = {0}" -f (($linhas | ForEach-Object { Get-Num $_ 'available_ram_mib' } | Measure-Object -Minimum).Minimum)))
$res.Add('marco | ws_mib | privada_mib | livre_mib | paginacao_mib | vram_ded_mib | vram_shr_mib | fps_base | fps_apresentado')
foreach ($m in Get-Content -LiteralPath $marcos) {
    $t, $nome = $m.Split("`t")
    if ($nome -notlike 'estavel*') { continue }
    $ate = [DateTime]::Parse($t).ToUniversalTime()
    $janela = @($linhas | Where-Object { $u = [DateTime]::Parse($_.utc).ToUniversalTime(); $u -le $ate -and $u -gt $ate.AddSeconds(-30) })
    $vals = 'working_set_mib', 'private_commit_mib', 'available_ram_mib', 'pagefile_total_mib', 'vram_dedicated_mib', 'vram_shared_mib', 'fps_base', 'fps_apresentado' |
        ForEach-Object { $k = $_; Get-Mediana ($janela | ForEach-Object { Get-Num $_ $k }) }
    $res.Add("$nome | " + ($vals -join ' | '))
}
$res | Set-Content -LiteralPath (Join-Path $dir 'resumo.txt') -Encoding UTF8
$res | Write-Output
"Pasta do teste: $dir"
