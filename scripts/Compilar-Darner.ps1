# Compila um worktree do Darner (cargo build --release -p darner) com o toolchain local.
# Uso: .\Compilar-Darner.ps1 -Worktree D:\Jogos\VIctory-tools\Darner-v20261204 [-Log build.log]
param(
    [Parameter(Mandatory = $true)][string]$Worktree,
    [string]$Log = 'build.log'
)
$ErrorActionPreference = 'Continue'
$t = 'D:\Jogos\VIctory-tools'
$msvc = "$t\msvc-compiler\Contents\VC\Tools\MSVC\14.44.35207"
$env:RUSTUP_HOME = "$t\rustup"
$env:CARGO_HOME = "$t\cargo"
$env:PATH = "$t\cargo\bin;$msvc\bin\Hostx64\x64;$env:PATH"
$env:LIB = "$t\msvc-sdk\crt\lib\x86_64;$t\msvc-sdk\sdk\lib\ucrt\x86_64;$t\msvc-sdk\sdk\lib\um\x86_64"
$env:INCLUDE = "$t\msvc-sdk\crt\include;$t\msvc-sdk\sdk\include\ucrt;$t\msvc-sdk\sdk\include\um;$t\msvc-sdk\sdk\include\shared"
Set-Location $Worktree
$t0 = Get-Date
cmd /c "cargo build --release --locked -p darner > ""$Worktree\$Log"" 2>&1"
$code = $LASTEXITCODE
Get-Content "$Worktree\$Log" -Tail 15
"build_exit=$code minutos=$([Math]::Round(((Get-Date) - $t0).TotalMinutes, 1))"
