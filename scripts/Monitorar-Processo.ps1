# Amostra RAM/VRAM/paginação de processos victory*.exe até o jogo fechar.
# Usado para builds com launcher próprio (ex.: foxhound), onde Testar-RAM.ps1 não lança o jogo.
param(
    [Parameter(Mandatory = $true)][string]$Saida,
    [int]$IntervaloSegundos = 3,
    [int]$DuracaoMaxSegundos = 7200,
    [int]$FimSemProcessoSegundos = 90
)
$ErrorActionPreference = 'Continue'
New-Item -ItemType Directory -Force (Split-Path -Parent $Saida) | Out-Null
$mib = { param($b) if ($null -ne $b) { [Math]::Round($b / 1MB, 1) } }
$fim = (Get-Date).AddSeconds($DuracaoMaxSegundos)
$ultimoVisto = Get-Date
while ((Get-Date) -lt $fim) {
    $procs = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^victory' })
    if ($procs.Count -eq 0) {
        if (((Get-Date) - $ultimoVisto).TotalSeconds -gt $FimSemProcessoSegundos) { break }
        Start-Sleep -Seconds $IntervaloSegundos
        continue
    }
    $ultimoVisto = Get-Date
    $p = $procs | Sort-Object WorkingSet64 -Descending | Select-Object -First 1
    $procId = $p.Id
    $cmd = (Get-CimInstance Win32_Process -Filter "ProcessId = $procId" -ErrorAction SilentlyContinue).CommandLine
    $modo = if ($cmd -match '"\s+(\w+)\s') { $Matches[1] } else { '' }
    $mem = Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory
    $gpu = @(Get-CimInstance Win32_PerfFormattedData_GPUPerformanceCounters_GPUProcessMemory -Filter "Name LIKE 'pid_${procId}_%'" -ErrorAction SilentlyContinue)
    $eng = @(Get-CimInstance Win32_PerfFormattedData_GPUPerformanceCounters_GPUEngine -Filter "Name LIKE 'pid_${procId}_%engtype_3D'" -ErrorAction SilentlyContinue)
    $ada = @(Get-CimInstance Win32_PerfFormattedData_GPUPerformanceCounters_GPUAdapterMemory -ErrorAction SilentlyContinue)
    $pf = @(Get-CimInstance Win32_PageFileUsage)
    $pp = Get-CimInstance Win32_PerfFormattedData_PerfProc_Process -Filter "IDProcess = $procId" -ErrorAction SilentlyContinue
    $cpu = if ($pp) { [Math]::Round($pp.PercentProcessorTime / [Environment]::ProcessorCount, 1) } else { $null }
    $t = $p.MainWindowTitle
    $fps = if ($t -match '(\d+(?:\.\d+)?) ?fps') { $Matches[1] } else { $null }
    [pscustomobject][ordered]@{
        utc                  = [DateTime]::UtcNow.ToString('o')
        local                = (Get-Date).ToString('HH:mm:ss')
        pid                  = $procId
        modo                 = $modo
        working_set_mib      = & $mib $p.WorkingSet64
        private_commit_mib   = & $mib $p.PrivateMemorySize64
        available_ram_mib    = $mem.AvailableMBytes
        system_commit_mib    = & $mib $mem.CommittedBytes
        commit_limit_mib     = & $mib $mem.CommitLimit
        pagefile_total_mib   = ($pf | Measure-Object CurrentUsage -Sum).Sum
        pages_in_per_sec     = $mem.PagesInputPersec
        proc_cpu_pct         = $cpu
        gpu_3d_pct           = ($eng | Measure-Object UtilizationPercentage -Sum).Sum
        vram_dedicated_mib   = & $mib ($gpu | Measure-Object DedicatedUsage -Sum).Sum
        vram_shared_mib      = & $mib ($gpu | Measure-Object SharedUsage -Sum).Sum
        vram_adapter_mib     = & $mib ($ada | Measure-Object DedicatedUsage -Sum).Sum
        fps_titulo           = $fps
        titulo               = $t
    } | Export-Csv -LiteralPath $Saida -NoTypeInformation -Append -Encoding UTF8
    Start-Sleep -Seconds $IntervaloSegundos
}
"$([DateTime]::UtcNow.ToString('o'))`tfim-monitor" | Add-Content -LiteralPath (Join-Path (Split-Path -Parent $Saida) 'marcos.txt')
