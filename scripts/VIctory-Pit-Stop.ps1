# VIctory Pit Stop: escolhe as opções do menu F1 antes de iniciar o jogo.
# Grava em VIctory-NVIDIA-data\victory-settings.txt (o mesmo arquivo do F1), preservando
# comentários e chaves que ele não mostra, e inicia "<exe> play game_scarlett_master.exe".
#
# Regras do "victory play" (apps/victory/src/play.rs) que valem aqui:
#  - chave ausente no arquivo = padrão do build (o primeiro valor de cada lista abaixo);
#  - chave com valor vazio = desligada (a variável é removida);
#  - no Series S a resolução interna decide o modo do DLSS (1080 DLAA, 720 Quality,
#    626 Balanced, 540 Performance); sem DLSS a cena fica em 720;
#  - frame generation só funciona com DLSS ligado; FSR 3 vai até 2X.

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$nomeLauncher = 'VIctory Pit Stop'
$raiz = Split-Path -Parent $MyInvocation.MyCommand.Path
$dados = Join-Path $raiz 'VIctory-NVIDIA-data'
$arquivo = Join-Path $dados 'victory-settings.txt'
$jogo = Join-Path $raiz 'game_scarlett_master.exe'
$escolhaExe = Join-Path $dados 'launcher-exe.txt'

$ON_UNSET = @(@('1', 'Ligado'), @('', 'Desligado'))
$UNSET_ON = @(@('', 'Desligado'), @('1', 'Ligado'))
$STAGES = @(@('2', '2'), @('1', '1'), @('0', '0 (desligado)'))

# Primeiro valor de cada lista = padrão do build (como no menu F1).
$itens = @(
    # Imagem
    @{ Aba = 'Imagem'; Var = 'VICTORY_MENU_CONSOLE'; Rotulo = 'Console'
       Valores = @(@('series-x', 'Series X'), @('series-s', 'Series S (mais rápido)'))
       Dica = 'Perfil do console emulado. Series S renderiza menos e é bem mais leve na RTX 2060.' }
    @{ Aba = 'Imagem'; Var = 'VICTORY_MENU_DLSS'; Rotulo = 'DLSS (qualidade)'
       Valores = @(@('quality', 'Quality'), @('balanced', 'Balanced'), @('performance', 'Performance'), @('dlaa', 'DLAA (nativo)'), @('off', 'Desligado'))
       Dica = 'Modo do DLSS. No Series S ele anda junto com a resolução interna. Desligado também desliga o frame gen.' }
    @{ Aba = 'Imagem'; Var = 'VICTORY_MENU_S_RES'; Rotulo = 'Resolução interna (Series S)'
       Valores = @(@('1080', '1920x1080 (DLAA)'), @('720', '1280x720 (Quality, o do jogo)'), @('626', '1113x626 (Balanced)'), @('540', '960x540 (Performance, mais rápido)'))
       Dica = 'Tamanho em que o jogo renderiza no Series S; a imagem final é 1920x1080. Muda o modo do DLSS junto.' }
    @{ Aba = 'Imagem'; Var = 'VICTORY_MENU_RES'; Rotulo = 'Imagem (Series X)'
       Valores = @(@('1440', '2560x1440'), @('1080to1440', '1080p para 1440p'), @('4k', '3840x2160'))
       Dica = 'Saída do perfil Series X. Só vale com o console Series X.' }
    @{ Aba = 'Imagem'; Var = 'VICTORY_DLSS_PRESET'; Rotulo = 'Modelo do DLSS (preset)'
       Valores = @(@('', 'Padrão'), @('k', 'K'), @('j', 'J'), @('m', 'M'), @('l', 'L'))
       Dica = 'Preset/modelo da rede do DLSS. K é o transformer; J/M/L são alternativas. Padrão deixa o driver escolher.' }

    # Frame gen e FPS
    @{ Aba = 'Frame gen e FPS'; Var = 'VICTORY_MENU_FRAMEGEN'; Rotulo = 'Frame generation'
       Valores = @(@('0', 'Desligado'), @('2', '2X'), @('3', '3X'), @('4', '4X'), @('5', '5X'), @('6', '6X'))
       Dica = 'Quadros mostrados por quadro renderizado. Precisa do DLSS ligado. FSR 3 vai só até 2X.' }
    @{ Aba = 'Frame gen e FPS'; Var = 'VICTORY_MENU_FG_TYPE'; Rotulo = 'Tipo de frame gen'
       Valores = @(@('auto', 'Automático'), @('dlss', 'DLSS'), @('fsr', 'FSR 3 (placas antigas)'))
       Dica = 'DLSS Frame Generation só existe em RTX 40 ou mais nova. Na RTX 2060 use FSR 3 (ou Automático).' }
    @{ Aba = 'Frame gen e FPS'; Var = 'VICTORY_MFG_UNLOCKER'; Rotulo = 'MFG unlocker (mod, RTX 20/30)'
       Valores = $UNSET_ON
       Dica = 'Mod de terceiros, baixado no próximo início. A NVIDIA não suporta; se o jogo falhar, desligue.' }
    @{ Aba = 'Frame gen e FPS'; Var = 'VICTORY_MENU_FPS'; Rotulo = 'Limite de FPS'
       Valores = @(@('1000', 'Sem limite'), @('120', '120'), @('60', '60'), @('30', '30 (o do jogo)'), @('15', '15'), @('12', '12'), @('10', '10'))
       Dica = 'Teto de quadros por segundo. Sem limite os menus rodam a centenas de fps.' }
    @{ Aba = 'Frame gen e FPS'; Var = 'VICTORY_FPS_LINE'; Rotulo = 'FPS no topo'
       Valores = @(@('1', 'Ligado'), @('0', 'Desligado'))
       Dica = 'Linha de FPS no alto da tela.' }
    @{ Aba = 'Frame gen e FPS'; Var = 'VICTORY_PANEL'; Rotulo = 'Painel de estatísticas (F3)'
       Valores = @(@('0', 'Desligado'), @('1', 'Ligado'))
       Dica = 'Painel aberto desde o início (F3 alterna no jogo).' }

    # Tela e controles
    @{ Aba = 'Tela e controles'; Var = 'VICTORY_FULLSCREEN'; Rotulo = 'Tela cheia (sem borda)'
       Valores = $UNSET_ON; Dica = 'Janela sem borda ocupando a tela.' }
    @{ Aba = 'Tela e controles'; Var = 'VICTORY_MOUSE_CAPTURE'; Rotulo = 'Capturar o mouse'
       Valores = $UNSET_ON; Dica = 'Prende o cursor na janela (F1 solta).' }
    @{ Aba = 'Tela e controles'; Var = 'VICTORY_MNK'; Rotulo = 'Mouse e teclado'
       Valores = $UNSET_ON; Dica = 'Teclas e sensibilidade em bindings.ini (%LOCALAPPDATA%\victory).' }
    @{ Aba = 'Tela e controles'; Var = 'VICTORY_IME_ENGLISH'; Rotulo = 'Teclado em inglês'
       Valores = $UNSET_ON; Dica = 'Força o layout inglês enquanto o jogo roda.' }

    # Gráficos
    @{ Aba = 'Gráficos'; Var = 'VICTORY_AMBIENT'; Rotulo = 'Estimativa de luz'
       Valores = @(@('0.8', '0.8'), @('1', '1'), @('0.5', '0.5'), @('', 'Desligada'))
       Dica = 'Luz ambiente estimada no lugar do ray tracing.' }
    @{ Aba = 'Gráficos'; Var = 'VICTORY_AMBIENT_SPECULAR'; Rotulo = 'Estimativa de reflexos'
       Valores = $ON_UNSET; Dica = 'Reflexos estimados no lugar do ray tracing.' }
    @{ Aba = 'Gráficos'; Var = 'VICTORY_AMBIENT_AIR'; Rotulo = 'Limite de neblina'
       Valores = @(@('1.5', '1.5'), @('1', '1'), @('2', '2'), @('', 'Sem limite'))
       Dica = 'Teto da neblina/ar.' }
    @{ Aba = 'Gráficos'; Var = 'VICTORY_WATER_LIGHT'; Rotulo = 'Luz da água'
       Valores = @(@('', 'Ligada'), @('0', 'Desligada')); Dica = 'Iluminação da água.' }
    @{ Aba = 'Gráficos'; Var = 'VICTORY_LEAVE_OUT'; Rotulo = 'Heat haze e decal defrag'
       Valores = @(@('02384a60fda6f2d0,731a39171b568298', 'Pulados'), @('', 'Rodar (mais lento, borra)'))
       Dica = 'Dois passes que borram a imagem e custam tempo.' }
    @{ Aba = 'Gráficos'; Var = 'VICTORY_EARLY_DEPTH'; Rotulo = 'Teste de profundidade antecipado'
       Valores = $ON_UNSET; Dica = 'Descarta pixels escondidos antes do shader.' }
    @{ Aba = 'Gráficos'; Var = 'VICTORY_BVH_BUILDER'; Rotulo = 'Ray tracing (lento, quebrado)'
       Valores = $UNSET_ON; Dica = 'Monta as estruturas de ray tracing. Lento e com defeitos.' }

    # Avançado
    @{ Aba = 'Avançado'; Var = 'VICTORY_PLAIN_SIDES'; Rotulo = 'Cópias em memória comum (RAM)'
       Valores = @(@('', 'Ligado'), @('0', 'Desligado (como antes)'))
       Dica = 'Só no build base: o lado CPU das cópias host fica em RAM paginável em vez de presa pra placa.' }
    @{ Aba = 'Avançado'; Var = 'VICTORY_WC_NO_BACK'; Rotulo = 'Pular cópias de volta grandes'
       Valores = $ON_UNSET; Dica = 'Não copia de volta buffers write-combined grandes.' }
    @{ Aba = 'Avançado'; Var = 'VICTORY_SOFT_VIEWS'; Rotulo = 'Soft views (sem travar no corte)'
       Valores = @(@('copies', 'Ligado'), @('', 'Desligado')); Dica = 'Evita congelamentos em cortes de cena.' }
    @{ Aba = 'Avançado'; Var = 'VICTORY_TEXTURE_NO_WAIT'; Rotulo = 'Textura sem esperar'
       Valores = $ON_UNSET; Dica = 'Não espera o mapeamento da textura antes de atualizar a cópia na GPU.' }
    @{ Aba = 'Avançado'; Var = 'VICTORY_RELAY'; Rotulo = 'Relay (velocidade, triângulos)'
       Valores = $STAGES; Dica = 'Submissões encadeadas.' }
    @{ Aba = 'Avançado'; Var = 'VICTORY_CARD_STEPS'; Rotulo = 'Card steps'
       Valores = $STAGES; Dica = 'Passos feitos na placa.' }
    @{ Aba = 'Avançado'; Var = 'VICTORY_INDIRECT_BATCH'; Rotulo = 'Indirect batch'
       Valores = $STAGES; Dica = 'Agrupa draws indiretos.' }
    @{ Aba = 'Avançado'; Var = 'VICTORY_CARD_BUFFERS_MIN_KB'; Rotulo = 'Comparações na placa a partir de (KB)'
       Valores = @(@('64', '64'), @('1024', '1024')); Dica = 'Tamanho mínimo de buffer com cópia na placa.' }
    @{ Aba = 'Avançado'; Var = 'VICTORY_PORT_CONSTANTS'; Rotulo = 'Heap de constantes no lugar'
       Valores = $UNSET_ON; Dica = 'Documentado como mais lento em placas de 12 GB.' }
    @{ Aba = 'Avançado'; Var = 'VICTORY_THIN'; Rotulo = 'Thin lists (cabeças podem sumir)'
       Valores = $ON_UNSET; Dica = 'Grava as listas do jogo em threads nossas. Sem ele, use Async submit pro frame gen.' }
    @{ Aba = 'Avançado'; Var = 'VICTORY_JOIN_PARTS'; Rotulo = 'Join parts'
       Valores = @(@('8', '8'), @('', '1 (desligado)')); Dica = 'Junta partes de submissões.' }
    @{ Aba = 'Avançado'; Var = 'VICTORY_ASYNC_SUBMIT'; Rotulo = 'Async submit (frame gen sem thin)'
       Valores = $UNSET_ON; Dica = 'Fila assíncrona; dá o frame gen sem Thin lists.' }
)

# Resolução interna do Series S <-> modo do DLSS.
$S_MODOS = @{ '1080' = 'dlaa'; '720' = 'quality'; '626' = 'balanced'; '540' = 'performance' }

function Read-Settings {
    $mapa = @{}
    if (Test-Path $arquivo) {
        foreach ($linha in [IO.File]::ReadAllLines($arquivo)) {
            $i = $linha.IndexOf('=')
            if ($linha.TrimStart().StartsWith('#') -or $i -lt 1) { continue }
            $mapa[$linha.Substring(0, $i).Trim()] = $linha.Substring($i + 1).Trim()
        }
    }
    return $mapa
}

$combos = @{}
$script:ligando = $false

function Get-Sel([string]$var) {
    $c = $combos[$var]
    if ($c.SelectedIndex -lt 0) { return '' }
    return [string]$c.Tag[$c.SelectedIndex]
}

function Set-Sel([string]$var, [string]$valor) {
    $c = $combos[$var]
    $i = [Array]::IndexOf([string[]]$c.Tag, $valor)
    if ($i -lt 0) {
        # Valor que a lista não tem (vindo do arquivo): mantido como está.
        $c.Tag = [string[]]($c.Tag + $valor)
        [void]$c.Items.Add("$valor (do arquivo)")
        $i = $c.Items.Count - 1
    }
    $c.SelectedIndex = $i
}

function Set-Values($mapa) {
    $script:ligando = $true
    foreach ($item in $itens) {
        $v = $item.Valores[0][0]
        if ($mapa.ContainsKey($item.Var)) { $v = $mapa[$item.Var] }
        Set-Sel $item.Var $v
    }
    # Sem resolução interna salva, ela vem do modo do DLSS (como no play.rs).
    if (-not $mapa.ContainsKey('VICTORY_MENU_S_RES')) {
        $s = '720'
        foreach ($k in $S_MODOS.Keys) { if ($S_MODOS[$k] -eq (Get-Sel 'VICTORY_MENU_DLSS')) { $s = $k } }
        Set-Sel 'VICTORY_MENU_S_RES' $s
    }
    # No Series S com DLSS ligado, a resolução interna manda no modo.
    if ((Get-Sel 'VICTORY_MENU_CONSOLE') -eq 'series-s' -and (Get-Sel 'VICTORY_MENU_DLSS') -ne 'off') {
        $m = $S_MODOS[(Get-Sel 'VICTORY_MENU_S_RES')]
        if ($m) { Set-Sel 'VICTORY_MENU_DLSS' $m }
    }
    $script:ligando = $false
    Update-State $null
}

function Update-State($mudou) {
    if ($script:ligando) { return }
    $script:ligando = $true
    $s = (Get-Sel 'VICTORY_MENU_CONSOLE') -eq 'series-s'
    $dlss = Get-Sel 'VICTORY_MENU_DLSS'
    if ($s -and $dlss -ne 'off') {
        if ($mudou -eq 'VICTORY_MENU_S_RES') {
            $modo = $S_MODOS[(Get-Sel 'VICTORY_MENU_S_RES')]
            if ($modo) { Set-Sel 'VICTORY_MENU_DLSS' $modo }
        } else {
            foreach ($k in $S_MODOS.Keys) { if ($S_MODOS[$k] -eq $dlss) { Set-Sel 'VICTORY_MENU_S_RES' $k } }
        }
    }
    if ($dlss -eq 'off') { Set-Sel 'VICTORY_MENU_S_RES' '720' }
    $combos['VICTORY_MENU_S_RES'].Enabled = $s -and $dlss -ne 'off'
    $combos['VICTORY_MENU_RES'].Enabled = -not $s
    $combos['VICTORY_MENU_FRAMEGEN'].Enabled = $dlss -ne 'off'
    $combos['VICTORY_MENU_FG_TYPE'].Enabled = $dlss -ne 'off'
    $combos['VICTORY_DLSS_PRESET'].Enabled = $dlss -ne 'off'
    $script:ligando = $false

    $avisos = @()
    if ($dlss -eq 'off' -and (Get-Sel 'VICTORY_MENU_FRAMEGEN') -ne '0') { $avisos += 'Frame gen precisa do DLSS ligado: vai ficar desligado.' }
    [int]$fgNumero = 0
    [void][int]::TryParse((Get-Sel 'VICTORY_MENU_FRAMEGEN'), [ref]$fgNumero)
    if ((Get-Sel 'VICTORY_MENU_FG_TYPE') -eq 'fsr' -and $fgNumero -gt 2) { $avisos += 'FSR 3 vai só até 2X.' }
    if ((Get-Sel 'VICTORY_THIN') -eq '' -and (Get-Sel 'VICTORY_ASYNC_SUBMIT') -eq '' -and (Get-Sel 'VICTORY_MENU_FRAMEGEN') -ne '0') { $avisos += 'Frame gen sem Thin lists precisa de Async submit.' }
    $aviso.Text = ($avisos -join '  ')
    Update-Summary
}

function Save-Settings {
    $valores = [ordered]@{}
    foreach ($item in $itens) { $valores[$item.Var] = Get-Sel $item.Var }
    $linhas = New-Object System.Collections.Generic.List[string]
    if (Test-Path $arquivo) { $linhas.AddRange([IO.File]::ReadAllLines($arquivo)) }
    $vistos = @{}
    for ($n = 0; $n -lt $linhas.Count; $n++) {
        $l = $linhas[$n]
        $i = $l.IndexOf('=')
        if ($l.TrimStart().StartsWith('#') -or $i -lt 1) { continue }
        $k = $l.Substring(0, $i).Trim()
        if ($valores.Contains($k)) {
            $linhas[$n] = "$k=$($valores[$k])"
            $vistos[$k] = $true
        }
    }
    $novos = @($valores.Keys | Where-Object { -not $vistos.ContainsKey($_) })
    if ($novos.Count -gt 0) {
        $linhas.Add('')
        $linhas.Add('# VIctory-Pit-Stop')
        foreach ($k in $novos) { $linhas.Add("$k=$($valores[$k])") }
    }
    $texto = ($linhas -join "`r`n") + "`r`n"
    [void][IO.Directory]::CreateDirectory($dados)
    $temporario = Join-Path $dados ([Guid]::NewGuid().ToString() + '.tmp')
    try {
        [IO.File]::WriteAllText($temporario, $texto, (New-Object System.Text.UTF8Encoding($false)))
        if ([IO.File]::Exists($arquivo)) {
            [IO.File]::Replace($temporario, $arquivo, [NullString]::Value)
        } else {
            [IO.File]::Move($temporario, $arquivo)
        }
    } finally {
        [IO.File]::Delete($temporario)
    }
    Sync-DarnerSettings $valores
}

# O Darner (builds de 2026-12-02+) lê darner-settings.txt, criado uma vez a partir deste
# arquivo. Leva para lá só as escolhas VICTORY_MENU_* do launcher (imagem, DLSS, FPS, frame
# gen), com o nome DARNER_; as chaves de motor ficam com os padrões do Darner.
function Sync-DarnerSettings($valores) {
    $darner = Join-Path $dados 'darner-settings.txt'
    if (-not (Test-Path -LiteralPath $darner -PathType Leaf)) { return }
    $menu = [ordered]@{}
    foreach ($k in $valores.Keys) {
        if ($k.StartsWith('VICTORY_MENU_') -and $k -ne 'VICTORY_MENU_SETTINGS_VERSION') { $menu['DARNER_' + $k.Substring(8)] = $valores[$k] }
    }
    $linhas = New-Object System.Collections.Generic.List[string]
    $linhas.AddRange([IO.File]::ReadAllLines($darner))
    $vistos = @{}
    for ($n = 0; $n -lt $linhas.Count; $n++) {
        $l = $linhas[$n]
        $i = $l.IndexOf('=')
        if ($l.TrimStart().StartsWith('#') -or $i -lt 1) { continue }
        $k = $l.Substring(0, $i).Trim()
        if ($menu.Contains($k)) { $linhas[$n] = "$k=$($menu[$k])"; $vistos[$k] = $true }
    }
    foreach ($k in $menu.Keys) { if (-not $vistos.ContainsKey($k)) { $linhas.Add("$k=$($menu[$k])") } }
    $texto = ($linhas -join "`r`n") + "`r`n"
    $temporario = Join-Path $dados ([Guid]::NewGuid().ToString() + '.tmp')
    try {
        [IO.File]::WriteAllText($temporario, $texto, (New-Object System.Text.UTF8Encoding($false)))
        [IO.File]::Replace($temporario, $darner, [NullString]::Value)
    } finally {
        [IO.File]::Delete($temporario)
    }
}

function Get-Exes {
    $lista = New-Object System.Collections.Generic.List[object]
    $rel = Join-Path $raiz 'victory.exe'
    if (Test-Path -LiteralPath $rel -PathType Leaf) { $lista.Add(@('Release oficial - victory.exe', $rel)) }
    # Darner (VIctory-NVIDIA renomeado): darner.exe ao lado do jogo ou em VIctory-NVIDIA-data\bin.
    $darner = Join-Path $raiz 'darner.exe'
    if (Test-Path -LiteralPath $darner -PathType Leaf) { $lista.Add(@('Darner - darner.exe', $darner)) }
    $binDados = Join-Path $dados 'bin'
    if (Test-Path -LiteralPath $binDados -PathType Container) {
        Get-ChildItem -LiteralPath $binDados -Filter 'darner*.exe' -File | ForEach-Object { $lista.Add(@("Darner - $($_.Name)", $_.FullName)) }
    }
    $base = Join-Path $dados 'bin\victory-ssd.exe'
    if (Test-Path -LiteralPath $base -PathType Leaf) { $lista.Add(@('Build base (RAM) - victory-ssd.exe', $base)) }
    $diag = Join-Path $dados 'bin\victory-diagnostico.exe'
    if (Test-Path -LiteralPath $diag -PathType Leaf) { $lista.Add(@('Diagnóstico local - victory-diagnostico.exe', $diag)) }
    $testes = @(
        (Join-Path (Split-Path -Parent $raiz) 'VIctory-tools\testes-ram\bin')
        'D:\Jogos\VIctory-tools\testes-ram\bin'
    ) | Select-Object -Unique
    foreach ($pasta in $testes) {
        if (Test-Path -LiteralPath $pasta -PathType Container) {
            Get-ChildItem -LiteralPath $pasta -Filter 'victory*.exe' -File | Sort-Object LastWriteTime -Descending | ForEach-Object {
                $lista.Add(@("Teste - $($_.Name)", $_.FullName))
            }
        }
    }
    $larp = Join-Path $larpRaiz 'bin\larp.exe'
    if (Test-Path -LiteralPath $larp -PathType Leaf) { $lista.Add(@('Teste - larp.exe (fork larp, compilado do fonte)', $larp)) }
    return $lista
}

# larp (fork Rust do VIctory, D:\Jogos\VIctory-tools\larp): outra CLI ("run <jogo> --execute") e
# variáveis LARP_*. As escolhas de imagem do launcher viram LARP_* (fixas na sessão); o resto fica
# no F10 do larp (settings.ini dele, em Larp\data). Ele compila os pipelines na própria janela,
# então não há preload. O log (stdout+stderr) vai para Larp\logs\larp-play-<data>.log.
# Pasta de execução do larp (bin\larp.exe, cache, data, logs, larp-extra.env). LARP_ROOT troca o caminho.
$larpRaiz = if ($env:LARP_ROOT) { $env:LARP_ROOT } else { 'D:\Jogos\VIctory-tools\larp\Larp' }

function Test-Larp([string]$exe) { return (Split-Path -Leaf $exe) -like 'larp*.exe' }

function Get-LarpVars {
    $vars = [ordered]@{
        LARP_GAME_DIR  = $raiz
        LARP_CACHE_DIR = Join-Path $larpRaiz 'cache'
        LARP_DATA_DIR  = Join-Path $larpRaiz 'data'
        LARP_DLSS_PATH = Join-Path $dados 'nvidia-sdk\Streamline\bin\x64'
        LARP_FSR_PATH  = Join-Path $dados 'amd-fidelityfx'
        LARP_NO_MODS   = '1'
        LARP_LANGUAGE  = 'pt-BR'
    }
    $dlss = Get-Sel 'VICTORY_MENU_DLSS'
    if ($dlss -eq 'off') {
        $vars['LARP_UPSCALER'] = 'off'
    } else {
        $vars['LARP_UPSCALER'] = 'dlss'
        # O larp não tem DLAA: nesse caso fica o modo dele (performance).
        # LARP_UPSCALER_SCALE só aceita número (0.33 a 1.0; larp-hle settings.rs), não o nome do modo.
        $escala = @{ quality = '0.667'; balanced = '0.58'; performance = '0.5' }
        if ($escala.ContainsKey($dlss)) { $vars['LARP_UPSCALER_SCALE'] = $escala[$dlss] }
        [int]$fg = 0
        [void][int]::TryParse((Get-Sel 'VICTORY_MENU_FRAMEGEN'), [ref]$fg)
        $vars['LARP_FRAME_GENERATION'] = if ($fg -le 1) { 'off' } else { '{0}x' -f [Math]::Min($fg, 4) }
        $tipo = Get-Sel 'VICTORY_MENU_FG_TYPE'
        if ($tipo -in @('dlss', 'fsr')) { $vars['LARP_FRAME_GENERATOR'] = $tipo }
    }
    # O larp só oferece 30, 40 e 60; outro limite fica com o do jogo.
    $fps = Get-Sel 'VICTORY_MENU_FPS'
    if ($fps -in @('30', '60')) { $vars['LARP_FRAME_RATE'] = $fps }
    if ((Get-Sel 'VICTORY_FULLSCREEN') -eq '1') { $vars['LARP_DISPLAY_MODE'] = 'borderless' }
    if ((Get-Sel 'VICTORY_MNK') -eq '1') { $vars['LARP_CONTROLS'] = 'mnk' }
    # Extras de teste: Larp\larp-extra.env, linhas LARP_NOME=valor (# comenta). Vencem as de cima.
    $extra = Join-Path $larpRaiz 'larp-extra.env'
    if (Test-Path -LiteralPath $extra -PathType Leaf) {
        foreach ($linha in [IO.File]::ReadAllLines($extra)) {
            if ($linha -match '^\s*(LARP_[A-Z0-9_]+)\s*=\s*(.*?)\s*$') { $vars[$matches[1]] = $matches[2] }
        }
    }
    return $vars
}

function Start-Larp([string]$exe) {
    $console = if ((Get-Sel 'VICTORY_MENU_CONSOLE') -eq 'series-s') { 'series-s' } else { 'series-x' }
    $pastaLogs = Join-Path $larpRaiz 'logs'
    [void][IO.Directory]::CreateDirectory($pastaLogs)
    $log = Join-Path $pastaLogs ('larp-play-{0}.log' -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
    $vars = Get-LarpVars
    $cabecalho = @("# Pit-Stop $(Get-Date -Format s)", "# exe $exe", "# console $console") + @($vars.Keys | ForEach-Object { "# $_=$($vars[$_])" })
    [IO.File]::WriteAllLines($log, [string[]]$cabecalho)
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = $env:ComSpec
    $psi.Arguments = '/c ""{0}" run "{1}" --execute --console {2} >> "{3}" 2>&1"' -f $exe, $jogo, $console, $log
    $psi.WorkingDirectory = Split-Path -Parent $exe
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    foreach ($k in $vars.Keys) { $psi.EnvironmentVariables[$k] = [string]$vars[$k] }
    $script:proc = [Diagnostics.Process]::Start($psi)
    $bJogar.Enabled = $false
    $dica.Text = "larp iniciado ($console). Log: $log"
    $form.WindowState = 'Minimized'
    $relogio.Start()
}

# ---------------- Janela ----------------
$bg = [Drawing.ColorTranslator]::FromHtml('#0E1218')
$surface = [Drawing.ColorTranslator]::FromHtml('#171D27')
$raised = [Drawing.ColorTranslator]::FromHtml('#222B39')
$ink = [Drawing.ColorTranslator]::FromHtml('#F0F4FA')
$muted = [Drawing.ColorTranslator]::FromHtml('#A7B4C6')
$accent = [Drawing.ColorTranslator]::FromHtml('#B6F675')
$warning = [Drawing.ColorTranslator]::FromHtml('#FFD08A')
$darkText = [Drawing.ColorTranslator]::FromHtml('#172313')
$fonte = New-Object Drawing.Font('Segoe UI', 10)
$form = New-Object Windows.Forms.Form
$form.Text = $nomeLauncher
$form.Font = $fonte
$form.BackColor = $bg
$form.ForeColor = $ink
$form.AutoScaleMode = 'Dpi'
$form.ClientSize = New-Object Drawing.Size(1060, 700)
$form.MinimumSize = New-Object Drawing.Size(910, 650)
$form.StartPosition = 'CenterScreen'

function New-Text([string]$texto, [int]$size = 10, $cor = $ink, [switch]$bold) {
    $label = New-Object Windows.Forms.Label
    $label.Text = $texto
    $label.ForeColor = $cor
    $estilo = if ($bold) { [Drawing.FontStyle]::Bold } else { [Drawing.FontStyle]::Regular }
    $label.Font = New-Object Drawing.Font('Segoe UI', $size, $estilo)
    $label.Dock = 'Fill'
    $label.TextAlign = 'MiddleLeft'
    return $label
}

function New-Botao([string]$texto, [int]$largura, [switch]$primario) {
    $b = New-Object Windows.Forms.Button
    $b.Text = $texto
    $b.Size = New-Object Drawing.Size($largura, 37)
    $b.FlatStyle = 'Flat'
    $b.FlatAppearance.BorderSize = 0
    $b.BackColor = $raised
    $b.ForeColor = $ink
    if ($primario) {
        $b.BackColor = $accent
        $b.ForeColor = $darkText
        $b.Font = New-Object Drawing.Font('Segoe UI', 11, [Drawing.FontStyle]::Bold)
    }
    $b.Cursor = [Windows.Forms.Cursors]::Hand
    return $b
}

function New-Combo {
    $c = New-Object Windows.Forms.ComboBox
    $c.DropDownStyle = 'DropDownList'
    $c.FlatStyle = 'Flat'
    $c.BackColor = $raised
    $c.ForeColor = $ink
    $c.DrawMode = 'OwnerDrawFixed'
    $c.ItemHeight = 23
    $c.Add_DrawItem({
        param($sender, $evento)
        if ($evento.Index -lt 0) { return }
        $disabled = -not $sender.Enabled
        $selected = ($evento.State -band [Windows.Forms.DrawItemState]::Selected) -ne 0
        $cor = if ($disabled) { $muted } elseif ($selected) { $accent } else { $ink }
        $fundo = if ($selected) { $surface } else { $raised }
        $brush = New-Object Drawing.SolidBrush($fundo)
        try { $evento.Graphics.FillRectangle($brush, $evento.Bounds) } finally { $brush.Dispose() }
        $flags = [Windows.Forms.TextFormatFlags]'Left, VerticalCenter, EndEllipsis, NoPrefix'
        $bounds = [Drawing.Rectangle]::Inflate($evento.Bounds, -5, 0)
        [Windows.Forms.TextRenderer]::DrawText($evento.Graphics, $sender.Items[$evento.Index], $sender.Font, $bounds, $cor, $flags)
        $evento.DrawFocusRectangle()
    })
    $c.Dock = 'Fill'
    return $c
}

function New-Grid([int]$colunas, [int[]]$alturas) {
    $grid = New-Object Windows.Forms.TableLayoutPanel
    $grid.Dock = 'Fill'
    $grid.Margin = New-Object Windows.Forms.Padding(0)
    $grid.ColumnCount = $colunas
    $grid.RowCount = $alturas.Count
    foreach ($altura in $alturas) {
        $estilo = if ($altura -eq 0) { 'Percent' } else { 'Absolute' }
        $valor = if ($altura -eq 0) { 100 } else { $altura }
        [void]$grid.RowStyles.Add((New-Object Windows.Forms.RowStyle($estilo, $valor)))
    }
    return $grid
}

$layout = New-Grid 2 @(0)
[void]$layout.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle('Absolute', 205)))
[void]$layout.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle('Percent', 100)))
$form.Controls.Add($layout)

$sidebar = New-Object Windows.Forms.FlowLayoutPanel
$sidebar.Dock = 'Fill'
$sidebar.Margin = New-Object Windows.Forms.Padding(0)
$sidebar.Padding = New-Object Windows.Forms.Padding(16, 25, 12, 12)
$sidebar.FlowDirection = 'TopDown'
$sidebar.WrapContents = $false
$sidebar.BackColor = $surface
$layout.Controls.Add($sidebar, 0, 0)
$marca = New-Text 'VIctory' 23 $ink -bold
$marca.Dock = 'None'
$marca.Size = New-Object Drawing.Size(160, 43)
$sidebar.Controls.Add($marca)
$submarca = New-Text 'PIT STOP' 11 $accent -bold
$submarca.Dock = 'None'
$submarca.Size = New-Object Drawing.Size(160, 23)
$submarca.Margin = New-Object Windows.Forms.Padding(3, 0, 3, 27)
$sidebar.Controls.Add($submarca)

$conteudo = New-Grid 1 @(60, 0, 109)
$conteudo.Padding = New-Object Windows.Forms.Padding(24, 13, 24, 15)
$layout.Controls.Add($conteudo, 1, 0)
$titulo = New-Text '' 23 $ink -bold
$conteudo.Controls.Add($titulo, 0, 0)
$area = New-Object Windows.Forms.Panel
$area.Dock = 'Fill'
$area.Margin = New-Object Windows.Forms.Padding(0)
$conteudo.Controls.Add($area, 0, 1)

$paginas = @{}
$nav = @{}
foreach ($nome in @('Início', 'Imagem', 'Frame gen e FPS', 'Tela e controles', 'Gráficos', 'Avançado', 'Diagnóstico')) {
    $page = New-Object Windows.Forms.Panel
    $page.Dock = 'Fill'
    $page.Visible = $false
    $area.Controls.Add($page)
    $paginas[$nome] = $page
    $botao = New-Botao $nome 172
    $botao.TextAlign = 'MiddleLeft'
    $botao.Padding = New-Object Windows.Forms.Padding(9, 0, 0, 0)
    $botao.Tag = $nome
    $botao.Add_Click({ param($sender, $eventArgs) Show-Page $sender.Tag })
    $sidebar.Controls.Add($botao)
    $nav[$nome] = $botao
}

function Show-Page([string]$nome) {
    foreach ($chave in $paginas.Keys) {
        $ativa = $chave -eq $nome
        $paginas[$chave].Visible = $ativa
        $nav[$chave].BackColor = if ($ativa) { $raised } else { $surface }
        $nav[$chave].ForeColor = if ($ativa) { $accent } else { $muted }
    }
    $titulo.Text = $nome
    $dica.Text = if ($nome -eq 'Início') { 'Perfis rápidos preenchem as opções. Salvar grava a configuração.' } elseif ($nome -eq 'Diagnóstico') { '' } else { 'Passe o mouse ou selecione uma opção para ver detalhes.' }
    if ($nome -eq 'Diagnóstico') { Update-Diagnostics }
}

$inicio = New-Grid 1 @(164, 89, 35, 105, 0)
$paginas['Início'].Controls.Add($inicio)
$hero = New-Grid 2 @(0)
[void]$hero.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle('Percent', 67)))
[void]$hero.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle('Percent', 33)))
$hero.BackColor = [Drawing.ColorTranslator]::FromHtml('#192D27')
$inicio.Controls.Add($hero, 0, 0)
$heroMain = New-Grid 1 @(62, 35, 0)
$heroMain.Padding = New-Object Windows.Forms.Padding(22, 11, 8, 13)
$hero.Controls.Add($heroMain, 0, 0)
$heroMain.Controls.Add((New-Text $nomeLauncher 30 $ink -bold), 0, 0)
$heroMain.Controls.Add((New-Text 'Build selecionado' 10 $accent -bold), 0, 1)
$cExe = New-Combo
$cExe.AccessibleName = 'Build selecionado'
$heroMain.Controls.Add($cExe, 0, 2)

$arte = New-Object Windows.Forms.Panel
$arte.Dock = 'Fill'
$arte.Margin = New-Object Windows.Forms.Padding(0)
$arte.Add_Paint({
    param($sender, $evento)
    $g = $evento.Graphics
    $g.SmoothingMode = 'AntiAlias'
    $largura = $sender.ClientSize.Width
    $altura = $sender.ClientSize.Height
    $base = [Math]::Min($altura, $largura)
    $g.TranslateTransform($largura * 0.58, $altura * 0.5)
    $g.ScaleTransform($base / 160, $base / 160)
    $g.RotateTransform(-19)
    $grade = New-Object Drawing.Pen([Drawing.Color]::FromArgb(44, $accent), 1)
    $orbita = New-Object Drawing.Pen([Drawing.Color]::FromArgb(100, $accent), 1)
    $foco = New-Object Drawing.Pen($accent, 2)
    try {
        foreach ($y in -120..120 | Where-Object { $_ % 16 -eq 0 }) {
            $g.DrawLine($grade, -180, $y, 180, $y)
        }
        foreach ($x in -176..176 | Where-Object { $_ % 16 -eq 0 }) {
            $g.DrawLine($grade, $x, -130, $x, 130)
        }
        foreach ($size in @(58, 84, 110, 136)) {
            $g.DrawEllipse($orbita, -$size, -[int]($size / 2), ($size * 2), $size)
        }
        $g.DrawArc($foco, -110, -55, 220, 110, 208, 63)
        $g.DrawArc($foco, -84, -42, 168, 84, 10, 63)
        $g.DrawLine($foco, -19, -14, 0, 14)
        $g.DrawLine($foco, 0, 14, 19, -14)
    } finally {
        $grade.Dispose()
        $orbita.Dispose()
        $foco.Dispose()
        $g.ResetTransform()
    }
})
$hero.Controls.Add($arte, 1, 0)
$exes = @(Get-Exes)
foreach ($e in $exes) { [void]$cExe.Items.Add($e[0]) }
if ($cExe.Items.Count -gt 0) { $cExe.SelectedIndex = 0 }
if (Test-Path -LiteralPath $escolhaExe -PathType Leaf) {
    $salvo = ([IO.File]::ReadAllText($escolhaExe)).Trim()
    for ($n = 0; $n -lt $exes.Count; $n++) {
        if ($exes[$n][1] -eq $salvo) { $cExe.SelectedIndex = $n }
    }
}

$resumo = New-Grid 4 @(0)
$inicio.Controls.Add($resumo, 0, 1)
$indicadores = @{}
foreach ($i in 0..3) {
    [void]$resumo.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle('Percent', 25)))
    $nome = @('Console', 'DLSS', 'Frame gen', 'Limite de FPS')[$i]
    $cartao = New-Grid 1 @(24, 0)
    $cartao.Margin = New-Object Windows.Forms.Padding(3, 9, 3, 5)
    $cartao.Padding = New-Object Windows.Forms.Padding(10, 7, 8, 8)
    $cartao.BackColor = $surface
    $cartao.Controls.Add((New-Text $nome 9 $muted), 0, 0)
    $indicadores[$nome] = New-Text '' 12 $ink -bold
    $cartao.Controls.Add($indicadores[$nome], 0, 1)
    $resumo.Controls.Add($cartao, $i, 0)
}

$inicio.Controls.Add((New-Text 'Perfis rápidos' 12 $ink -bold), 0, 2)
$perfis = New-Grid 3 @(0)
$inicio.Controls.Add($perfis, 0, 3)
foreach ($i in 0..2) {
    [void]$perfis.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle('Percent', (100 / 3))))
    $perfil = @(
        @{ Nome = 'Equilibrado'; Linha = '626p · DLSS Balanced · FG desligado'; Res = '626'; Dlss = 'balanced'; Fg = '0' }
        @{ Nome = 'Desempenho'; Linha = '540p · DLSS Performance · FG desligado'; Res = '540'; Dlss = 'performance'; Fg = '0' }
        @{ Nome = 'FSR 3 2X'; Linha = '626p · DLSS Balanced · FG 2X'; Res = '626'; Dlss = 'balanced'; Fg = '2' }
    )[$i]
    $cartao = New-Grid 1 @(41, 28, 27)
    $cartao.Margin = New-Object Windows.Forms.Padding(3, 2, 3, 0)
    $cartao.Padding = New-Object Windows.Forms.Padding(10, 2, 8, 0)
    $cartao.BackColor = $surface
    $botao = New-Botao $perfil.Nome 150
    $botao.Dock = 'Fill'
    $botao.AccessibleDescription = "Aplica $($perfil.Linha) em Series S, limite de 30 FPS."
    $botao.Tag = $perfil
    $botao.Add_Click({ param($sender, $eventArgs) Apply-QuickProfile $sender.Tag })
    $cartao.Controls.Add($botao, 0, 0)
    $cartao.Controls.Add((New-Text $perfil.Linha 9 $muted), 0, 1)
    $cartao.Controls.Add((New-Text 'Series S · Limite de 30 FPS' 9 $muted), 0, 2)
    $perfis.Controls.Add($cartao, $i, 0)
}

$tabelas = @{}
foreach ($nome in @('Imagem', 'Frame gen e FPS', 'Tela e controles', 'Gráficos', 'Avançado')) {
    $pg = $paginas[$nome]
    $pg.AutoScroll = $true
    $t = New-Grid 2 @()
    $t.Dock = 'Top'
    $t.AutoSize = $true
    $t.AutoSizeMode = 'GrowAndShrink'
    [void]$t.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle('Percent', 51)))
    [void]$t.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle('Percent', 49)))
    $pg.Controls.Add($t)
    $tabelas[$nome] = $t
}

$dica = New-Text 'Passe o mouse ou selecione uma opção para ver detalhes.' 9 $muted
$aviso = New-Text '' 10 $warning
$dicas = @{}
$tooltips = New-Object Windows.Forms.ToolTip

foreach ($item in $itens) {
    $t = $tabelas[$item.Aba]
    $r = New-Text $item.Rotulo
    $r.Padding = New-Object Windows.Forms.Padding(10, 0, 0, 0)
    $c = New-Combo
    $c.Name = $item.Var
    $c.AccessibleName = $item.Rotulo
    $c.AccessibleDescription = $item.Dica
    $c.Margin = New-Object Windows.Forms.Padding(8, 9, 12, 4)
    foreach ($v in $item.Valores) { [void]$c.Items.Add($v[1]) }
    $c.Tag = [string[]]@($item.Valores | ForEach-Object { $_[0] })
    $dicas[$item.Var] = $item.Dica
    $tooltips.SetToolTip($r, $item.Dica)
    $c.Add_SelectedIndexChanged({ param($s, $e) Update-State $s.Name })
    $c.Add_Enter({ param($s, $e) $dica.Text = $dicas[$s.Name] })
    $c.Add_MouseEnter({ param($s, $e) $dica.Text = $dicas[$s.Name] })
    $linha = $t.RowStyles.Count
    $t.RowCount = $linha + 1
    [void]$t.RowStyles.Add((New-Object Windows.Forms.RowStyle('Absolute', 47)))
    $r.BackColor = if ($linha % 2 -eq 0) { $surface } else { $bg }
    $t.Controls.Add($r, 0, $linha)
    $t.Controls.Add($c, 1, $linha)
    $combos[$item.Var] = $c
}
# Linha vazia no fim: o espaço que sobra fica nela, não na última opção.
# A tabela com altura automática deixa o espaço restante no painel de rolagem.

$diagnostico = New-Grid 1 @(0, 53)
$paginas['Diagnóstico'].Controls.Add($diagnostico)
$diagText = New-Object Windows.Forms.TextBox
$diagText.Dock = 'Fill'
$diagText.Multiline = $true
$diagText.ReadOnly = $true
$diagText.ScrollBars = 'Vertical'
$diagText.BorderStyle = 'FixedSingle'
$diagText.BackColor = $surface
$diagText.ForeColor = $ink
$diagText.Font = New-Object Drawing.Font('Consolas', 11)
$diagText.AccessibleName = 'Resultado do diagnóstico'
$diagnostico.Controls.Add($diagText, 0, 0)
$diagActions = New-Object Windows.Forms.FlowLayoutPanel
$diagActions.Dock = 'Fill'
$diagActions.WrapContents = $false
$diagActions.Padding = New-Object Windows.Forms.Padding(0, 7, 0, 0)
$bAtualizar = New-Botao 'Atualizar' 97
$bPasta = New-Botao 'Pasta do jogo' 118
$bLogs = New-Botao 'Pasta de logs' 116
$bUltimoLog = New-Botao 'Último log' 105
$bAbrir = New-Botao 'Configuração' 121
$diagActions.Controls.AddRange(@($bAtualizar, $bPasta, $bLogs, $bUltimoLog, $bAbrir))
$diagnostico.Controls.Add($diagActions, 0, 1)
$logs = Join-Path $dados 'logs'

function Get-SelectedExe {
    if ($cExe.SelectedIndex -ge 0) { return $exes[$cExe.SelectedIndex][1] }
}

function Get-RunningGame {
    Get-Process -Name 'victory*', 'larp*', 'game_scarlett_master' -ErrorAction SilentlyContinue
}

function Update-Diagnostics {
    $exe = Get-SelectedExe
    $files = [ordered]@{
        'Executável do build' = $exe
        'Executável do jogo' = $jogo
        'Shaders' = Join-Path $raiz 'shaders.rpf'
        'Texturas' = Join-Path $raiz 'textures.rpf'
        'Configuração' = $arquivo
    }
    $linhas = foreach ($key in $files.Keys) {
        $path = $files[$key]
        $status = if ($path -and (Test-Path -LiteralPath $path -PathType Leaf)) { 'OK' } else { 'Ausente' }
        "$key  [$status]"
        if ($path) { "  $path" }
    }
    $latest = Get-ChildItem -LiteralPath $logs -Filter '*.log' -File -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1
    $running = if (Get-RunningGame) { 'Em execução' } else { 'Fechado' }
    $diagText.Lines = @('', "Jogo  [$running]", '') + $linhas + @('', 'Último log') +
        $(if ($latest) { "  $($latest.Name)" } else { '  Nenhum arquivo .log encontrado.' })
    $bUltimoLog.Enabled = $null -ne $latest
    $bUltimoLog.Tag = if ($latest) { $latest.FullName }
    $bLogs.Enabled = Test-Path -LiteralPath $logs -PathType Container
    $bAbrir.Enabled = Test-Path -LiteralPath $arquivo -PathType Leaf
}

# Rodapé: dica, aviso, exe, botões.
# O seletor do executável fica no início, acima do resumo da configuração.
$rodape = New-Grid 1 @(26, 37, 0)
$conteudo.Controls.Add($rodape, 0, 2)
$rodape.Controls.Add($dica, 0, 0)
$rodape.Controls.Add($aviso, 0, 1)
$botoes = New-Object Windows.Forms.FlowLayoutPanel
$botoes.Dock = 'Fill'
$botoes.FlowDirection = 'RightToLeft'
$botoes.WrapContents = $false
$bJogar = New-Botao 'Jogar' 145 -primario
$bSalvar = New-Botao 'Salvar' 99
$bPadrao = New-Botao 'Padrões do build' 149
$botoes.Controls.AddRange(@($bJogar, $bSalvar, $bPadrao))
$rodape.Controls.Add($botoes, 0, 2)

function Update-Summary {
    $console = if ((Get-Sel 'VICTORY_MENU_CONSOLE') -eq 'series-s') { 'Series S' } else { $combos['VICTORY_MENU_CONSOLE'].Text }
    $fg = Get-Sel 'VICTORY_MENU_FRAMEGEN'
    $fps = Get-Sel 'VICTORY_MENU_FPS'
    $indicadores['Console'].Text = $console
    $indicadores['DLSS'].Text = $combos['VICTORY_MENU_DLSS'].Text
    $indicadores['Frame gen'].Text = if ($fg -eq '0' -or (Get-Sel 'VICTORY_MENU_DLSS') -eq 'off') { 'Desligado' } else { "$($combos['VICTORY_MENU_FRAMEGEN'].Text)" }
    $indicadores['Limite de FPS'].Text = if ($fps -eq '1000') { 'Sem limite' } else { "$fps FPS" }
}

function Apply-QuickProfile($perfil) {
    $atual = @{}
    foreach ($item in $itens) { $atual[$item.Var] = Get-Sel $item.Var }
    $atual['VICTORY_MENU_CONSOLE'] = 'series-s'
    $atual['VICTORY_MENU_DLSS'] = $perfil.Dlss
    $atual['VICTORY_MENU_S_RES'] = $perfil.Res
    $atual['VICTORY_MENU_FRAMEGEN'] = $perfil.Fg
    $atual['VICTORY_MENU_FPS'] = '30'
    if ($perfil.Fg -eq '2') {
        $atual['VICTORY_MENU_FG_TYPE'] = 'fsr'
        $atual['VICTORY_MFG_UNLOCKER'] = ''
        $atual['VICTORY_ASYNC_SUBMIT'] = '1'
    }
    Set-Values $atual
    $dica.Text = "Perfil $($perfil.Nome) aplicado. Salve para gravar as opções."
}

function Save-LauncherChoices {
    if (Get-RunningGame) { throw 'Feche o jogo antes de salvar pelo launcher.' }
    Save-Settings
    $exe = Get-SelectedExe
    if ($exe -and (Test-Path -LiteralPath $exe -PathType Leaf)) {
        [IO.File]::WriteAllText($escolhaExe, $exe)
    }
}

function Open-Local([string]$path) {
    try {
        if (-not (Test-Path -LiteralPath $path)) { throw 'Arquivo ou pasta indisponível.' }
        Invoke-Item -LiteralPath $path -ErrorAction Stop
    } catch { $dica.Text = $_.Exception.Message }
}

$bAtualizar.Add_Click({ Update-Diagnostics })
$bPasta.Add_Click({ Open-Local $raiz })
$bLogs.Add_Click({ Open-Local $logs })
$bUltimoLog.Add_Click({ Open-Local $bUltimoLog.Tag })
$bAbrir.Add_Click({
    try {
        if (-not (Test-Path -LiteralPath $arquivo -PathType Leaf)) { throw 'Arquivo de configuração indisponível.' }
        Start-Process notepad.exe -ArgumentList ('"{0}"' -f $arquivo) -ErrorAction Stop
    } catch { $dica.Text = $_.Exception.Message }
})
$bSalvar.Add_Click({
    try {
        Save-LauncherChoices
        $dica.Text = 'Configuração salva.'
    } catch {
        [void][Windows.Forms.MessageBox]::Show($form, $_.Exception.Message, 'Erro ao salvar')
    }
})
$bPadrao.Add_Click({
    Set-Values @{}
    $dica.Text = 'Padrões do build carregados. Salve para gravar as opções.'
})

$script:proc = $null
$relogio = New-Object Windows.Forms.Timer
$relogio.Interval = 1000
$relogio.Add_Tick({
    if ($script:proc -and $script:proc.HasExited) {
        $relogio.Stop()
        $codigo = $script:proc.ExitCode
        $script:proc.Dispose()
        $script:proc = $null
        $form.WindowState = 'Normal'
        $bJogar.Enabled = $cExe.SelectedIndex -ge 0
        $dica.Text = if ($codigo -eq 0) { 'Jogo encerrado.' } else { "O jogo fechou com código $codigo. Consulte Diagnóstico." }
        Update-Diagnostics
    }
})
$form.Add_FormClosed({ $relogio.Dispose(); if ($script:proc) { $script:proc.Dispose() } })

$bJogar.Enabled = $cExe.SelectedIndex -ge 0
$cExe.Add_SelectedIndexChanged({
    $bJogar.Enabled = $cExe.SelectedIndex -ge 0 -and $null -eq $script:proc
    Update-Diagnostics
})
$bJogar.Add_Click({
    try {
        $exe = Get-SelectedExe
        if (-not $exe -or -not (Test-Path -LiteralPath $exe -PathType Leaf)) { throw 'Executável do build indisponível.' }
        if (-not (Test-Path -LiteralPath $jogo -PathType Leaf)) { throw "Executável do jogo indisponível em $jogo" }
        Save-LauncherChoices
        if (Test-Larp $exe) { Start-Larp $exe; return }
        # Build novo neste VICTORY_HOME: os shaders saem todos durante o jogo (tela preta por
        # 10-15 min). "preload" faz isso antes, numa janela própria, e então inicia o jogo.
        # A marca vale por exe (hash) e driver; preload interrompido continua de onde parou.
        $driver = (Get-CimInstance Win32_VideoController | Where-Object Name -match 'NVIDIA|AMD|Radeon|Intel' | Select-Object -First 1).DriverVersion
        $hash = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash.Substring(0, 16)
        $marca = Join-Path $dados ("warmed\pitstop-{0}-{1}.txt" -f $hash, ($driver -replace '[^\w.]', ''))
        if (-not (Test-Path -LiteralPath $marca)) {
            $r = [Windows.Forms.MessageBox]::Show($form, "Este build ainda não tem os shaders preparados.`n`nSim: prepara agora (uma vez, 10-15 min numa janela de console) e abre o jogo em seguida.`nNão: abre o jogo direto (tela preta enquanto compila).", 'Preparar shaders', 'YesNoCancel', 'Question')
            if ($r -eq 'Cancel') { return }
            if ($r -eq 'Yes') {
                New-Item -ItemType Directory -Force (Split-Path -Parent $marca) | Out-Null
                [Environment]::SetEnvironmentVariable('VICTORY_HOME', $dados, 'Process')
                $cmd = '/c "title Preparando shaders - {3} & "{0}" preload "{1}" && type nul > "{2}" && "{0}" play "{1}""' -f $exe, $jogo, $marca, (Split-Path -Leaf $exe)
                $script:proc = Start-Process -FilePath $env:ComSpec -ArgumentList $cmd -WorkingDirectory $raiz -PassThru
                $null = $script:proc.Handle
                $bJogar.Enabled = $false
                $dica.Text = 'Preparando shaders na janela de console; o jogo abre ao terminar.'
                $relogio.Start()
                return
            }
        }
        $psi = New-Object Diagnostics.ProcessStartInfo
        $psi.FileName = $exe
        $psi.Arguments = 'play "{0}"' -f $jogo
        $psi.WorkingDirectory = $raiz
        $psi.UseShellExecute = $false
        $psi.EnvironmentVariables['VICTORY_HOME'] = $dados
        $script:proc = [Diagnostics.Process]::Start($psi)
        $bJogar.Enabled = $false
        $form.WindowState = 'Minimized'
        $relogio.Start()
    } catch {
        [void][Windows.Forms.MessageBox]::Show($form, $_.Exception.Message, 'Erro ao iniciar')
    }
})

# Aberto por um atalho "minimizado/oculto", o Windows aplicaria isso à janela: mostra sempre.
if (-not ('Launcher.Win' -as [type])) {
    Add-Type -Namespace Launcher -Name Win -MemberDefinition '[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);'
}
$form.Add_Shown({ [void][Launcher.Win]::ShowWindow($form.Handle, 9); $form.Activate() })

Set-Values (Read-Settings)
Show-Page 'Início'
# (Teste: carregado com ". .\VIctory-Pit-Stop.ps1" e esta variável, não abre a janela.)
if ($env:VICTORY_LAUNCHER_TESTE -eq '1') { return }
[void]$form.ShowDialog()

