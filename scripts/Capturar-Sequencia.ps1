param(
    [Parameter(Mandatory = $true)][string]$Pasta,
    [int]$Quadros = 80,
    [int]$IntervaloMs = 100,
    [int]$MinDraws = 1000,
    [int]$TimeoutSegundos = 600,
    [int]$AtrasoSegundos = 0
)
# Espera o jogo estar em primeiro plano e em gameplay (draws/frame >= MinDraws no titulo),
# entao captura uma sequencia de quadros da tela principal.
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type @'
using System; using System.Runtime.InteropServices;
public class FG { [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow(); }
'@
New-Item -ItemType Directory -Force $Pasta | Out-Null
$limite = (Get-Date).AddSeconds($TimeoutSegundos)
while ((Get-Date) -lt $limite) {
    $g = Get-Process | Where-Object { $_.ProcessName -like 'victory*' -and $_.MainWindowHandle -ne 0 } | Select-Object -First 1
    if ($g) {
        $g.Refresh()
        $ok = ([FG]::GetForegroundWindow() -eq $g.MainWindowHandle) -and
              ($g.MainWindowTitle -match '(\d+) draws') -and ([int]$matches[1] -ge $MinDraws)
        if ($ok) { break }
    }
    Start-Sleep -Milliseconds 500
}
if ((Get-Date) -ge $limite) { "timeout"; exit 1 }
if ($AtrasoSegundos -gt 0) { Start-Sleep -Seconds $AtrasoSegundos }
# Salva cada quadro na hora (JPEG) para nao segurar ~8 MB por quadro na RAM do jogo.
$b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$img = New-Object System.Drawing.Bitmap $b.Width, $b.Height
$gr = [System.Drawing.Graphics]::FromImage($img)
$sw = [Diagnostics.Stopwatch]::StartNew()
for ($i = 0; $i -lt $Quadros; $i++) {
    $gr.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
    $img.Save(("{0}\f{1:D3}-{2}ms.jpg" -f $Pasta, $i, $sw.ElapsedMilliseconds), [System.Drawing.Imaging.ImageFormat]::Jpeg)
    Start-Sleep -Milliseconds $IntervaloMs
}
$gr.Dispose(); $img.Dispose()
"capturado $Quadros quadros em $($sw.ElapsedMilliseconds) ms -> $Pasta"