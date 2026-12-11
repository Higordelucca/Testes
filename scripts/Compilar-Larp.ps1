# Compila o larp (fork Rust do VIctory) do código-fonte: cargo build --release -p larp.
# Mesmo toolchain local do Compilar-Darner.ps1; DXC aponta pro dxc.exe do nuget (Microsoft.Direct3D.DXC),
# que o build.rs usa pra compilar shaders\replace\*.hlsl em target\shader-replace\*.dxil.
# Uso: .\Compilar-Larp.ps1 [-Src D:\Jogos\VIctory-tools\larp\src] [-Log build.log]
param(
    [string]$Src = 'D:\Jogos\VIctory-tools\larp\src',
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
$env:DXC = "$t\larp\deps\microsoft.direct3d.dxc\build\native\bin\x64\dxc.exe"
Set-Location $Src
$t0 = Get-Date
cmd /c "cargo build --release --locked -p larp > ""$Src\$Log"" 2>&1"
$code = $LASTEXITCODE
Get-Content "$Src\$Log" -Tail 15
"build_exit=$code minutos=$([Math]::Round(((Get-Date) - $t0).TotalMinutes, 1))"
