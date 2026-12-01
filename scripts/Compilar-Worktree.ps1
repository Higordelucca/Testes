# Compila um worktree do VIctory-NVIDIA com o toolchain local (Rust 1.98.1 + MSVC 14.44 + SDK 10.0.26100).
# Uso: .\Compilar-Worktree.ps1 -Worktree D:\Jogos\VIctory-tools\VIctory-NVIDIA-hostfloat [-Perfil release|diag] [-Testes]
param(
    [Parameter(Mandatory = $true)][string]$Worktree,
    [ValidateSet('release', 'diag')][string]$Perfil = 'release',
    [switch]$Testes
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
if ($Testes) {
    cmd /c "cargo test --locked --release -p victory-shader host_forms > ""$Worktree\build-test.log"" 2>&1"; Get-Content "$Worktree\build-test.log" -Tail 15
    "testes_exit=$LASTEXITCODE"
}
if ($Perfil -eq 'diag') {
    cmd /c "cargo build --locked --profile diag -p victory --features diagnostics > ""$Worktree\build.log"" 2>&1"; Get-Content "$Worktree\build.log" -Tail 20
} else {
    cmd /c "cargo build --release --locked -p victory > ""$Worktree\build.log"" 2>&1"; Get-Content "$Worktree\build.log" -Tail 20
}
"build_exit=$LASTEXITCODE minutos=$([Math]::Round(((Get-Date) - $t0).TotalMinutes, 1))"

