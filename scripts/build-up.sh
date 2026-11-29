#!/bin/sh
# Build diag do worktree RAM com o toolchain local (sem variáveis globais).
T=/d/Jogos/VIctory-tools
export RUSTUP_HOME="D:\Jogos\VIctory-tools\rustup" CARGO_HOME="D:\Jogos\VIctory-tools\cargo"
M="$T/msvc-compiler/Contents/VC/Tools/MSVC/14.44.35207"
S="D:\Jogos\VIctory-tools\msvc-sdk"
export PATH="$M/bin/Hostx64/x64:$T/rustup/toolchains/1.98.1-x86_64-pc-windows-msvc/bin:$PATH"
export LIB="$S\crt\lib\x86_64;$S\sdk\lib\um\x86_64;$S\sdk\lib\ucrt\x86_64"
export INCLUDE="$S\crt\include;$S\sdk\include\ucrt;$S\sdk\include\um;$S\sdk\include\shared"
cd $T/VIctory-NVIDIA-up && cargo "$@"
