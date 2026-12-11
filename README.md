Testes 16gb

Diário de testes e ajustes para rodar o VIctory-NVIDIA, hoje chamado **Darner** (camada de compatibilidade Xbox Series → PC, Rust/D3D12), e o fork **larp**, num PC modesto. O foco é RAM, fps, estabilidade e defeitos de textura.

## ⭐ Melhor versão até agora (2026-12-10): larp v1.3.1-rc.3 + XeFG 2X (LARP26b)

| | **LARP26b** |
|---|---|
| Código | larp tag `v1.3.1-rc.3` (commit `e142346`), compilado do fonte ([`scripts/Compilar-Larp.ps1`](scripts/Compilar-Larp.ps1)). Oficial hoje: `git.larpcity.xyz/larpcity/larp` |
| Configuração | [`config/larp/larp-extra.env`](config/larp/larp-extra.env) + [`config/larp/settings-ini-alterados.txt`](config/larp/settings-ini-alterados.txt) |
| Saída / render | 1920x1080 / DLSS 0.667 (1280x720), preset M |
| Frame gen | DLSS-G pedido pelo jogo, gerado pela Intel **XeFG 2X** via OptiScaler 0.9.5 ([`OptiScaler.ini`](config/larp/OptiScaler.ini)) + MFG Unlocker 1.7.3 + fakenvapi |
| Jogo (`settings.ini`) | `frame_rate=60`, `reflex=boost`, RT do jogo ligado mas baixo, `rt_dynamic_shadows=off` |
| Outros | `LARP_PIPELINE_WAIT_MS=8` (não espera pipeline gráfico novo mais de 8 ms) |
| fps real do jogo (med / p10) | 16.1 / 13.2; ~30 na tela com o FG |
| Ritmo | var95 10.2 ms, 0 travadas ≥400 ms em 13.5 min |
| Relato | fluidez "parece 60", sem o ghost do MVFG, atraso menor com o fakenvapi; "gráficos perfeitos" desde o LARP23 |
| Detalhes | [LARP1–LARP16](testes/LARP1-LARP16-larp-20261205-06.md), [LARP17–LARP28](testes/LARP17-LARP28-larp-20261206-10.md) |

Por que larp e não Darner: na mesma faixa de draws, o larp gasta 6–14 ms de CPU por quadro contra 48–66 ms do Darner, e roda com o RT do jogo ligado. No Darner a cidade fica em 12–13 fps com qualquer config ([D6–V4](testes/D6-V4-T1-darner-v20261204-20261205.md)). O limite agora é a GPU: em 8–10k draws a RTX 2060 fica a 100% e o fps real cai para 12–14.

Defeitos que sobraram:

- Cena pesada (8–10k draws) a 12–14 fps reais: limite da placa.
- Travadas de ~1 s ao entrar em área nova, quando pipelines nunca vistos são compilados. Diminuem conforme o cache enche.
- Versões novas que mudam o tradutor recompilam tudo (~30 min com `LARP_PRELOAD_THREADS=max`).

## Como usar (larp)

**Requisitos:** os mesmos do Darner (abaixo), mais o seu próprio dump do jogo. Nenhum arquivo do jogo vem aqui.

1. **Memória virtual** de 32–40 GB no SSD ([abaixo](#memória-virtual-swap-obrigatória-em-16-gib)).
2. **Compile o larp** (GPL-3) do fonte na tag `v1.3.1-rc.3`: `cargo build --release --locked -p larp`. Precisa do DXC (`Microsoft.Direct3D.DXC` do NuGet) na variável `DXC` e do D3D12 Agility SDK; o [`scripts/Compilar-Larp.ps1`](scripts/Compilar-Larp.ps1) mostra o ambiente usado aqui. Copie `target\release\larp.exe` e `target\shader-replace\` para `Larp\bin`. **Não rode `larp.exe` pronto de link.**
3. **Pasta do larp** (padrão `D:\Jogos\VIctory-tools\larp\Larp`, ou defina `LARP_ROOT`): `bin\` (exe, shader-replace, D3D12 Agility), `cache\`, `data\`, `logs\` e o [`larp-extra.env`](config/larp/larp-extra.env).
4. **Perfil NVIDIA** do exe: rode uma vez, como administrador, `larp.exe nv-profile --mb 2048`.
5. **XeFG (opcional, recomendado):** em `Larp\bin`, ponha o `OptiScaler.dll` do release oficial 0.9.5 como `dxgi.dll`, o [`OptiScaler.ini`](config/larp/OptiScaler.ini), as `libxess*.dll` e `libxell.dll` do mesmo pacote, o `fakenvapi.dll` + [`fakenvapi.ini`](config/larp/fakenvapi.ini) e o MFG Unlocker 1.7.3 como `winmm.dll`. Confira os hashes dos releases. Sem XeFG, use `LARP_FRAME_GENERATOR=mvfg` no `larp-extra.env`.
6. **Abra o [`VIctory-Pit-Stop.cmd`](scripts/VIctory-Pit-Stop.cmd)** e escolha `Teste - larp.exe`. O Pit-Stop passa as escolhas como variáveis `LARP_*`; as linhas do `larp-extra.env` vencem. Na primeira vez o larp compila os pipelines na própria janela (o jogo só aceita comandos quando a fila acaba).
7. **No jogo:** F10 abre o menu do larp (grava em `Larp\data\<título>\settings.ini`). Ajuste os valores de [`settings-ini-alterados.txt`](config/larp/settings-ini-alterados.txt). **Não volte `frame_rate` e `reflex` para o padrão**: com 30 e Reflex normal o jogo parece travado.
8. **Medir:** `python scripts\analisar_log_larp.py Larp\logs\larp-play-<data>.log` (fps real por faixa de draws e ritmo).

## Versão anterior: Darner v2026.12.02.02 (2026-12-03), ~15 fps estáveis

Duas opções, conforme a preferência: sem frame gen (D4, mais limpo) ou com FSR 3 2X (FG2, ~30 na tela).

| | **D4: sem frame gen** | **FG2: com FSR 3 2X** |
|---|---|---|
| Código | Darner tag `v2026.12.02.02` (commit `fa84f7e6`), compilado do fonte | igual |
| Configuração | [`config/darner-settings-recomendado.txt`](config/darner-settings-recomendado.txt) | [`config/darner-settings-fg.txt`](config/darner-settings-fg.txt) |
| Upscaler | DLSS Performance (Series S, resolução interna 540), preset K | igual |
| Limite de fps | 15 | 15 renderizados, ~30 na tela |
| Textura | `DARNER_TEXTURE_QUALITY=high` | igual + `DARNER_TEX_PARK_LESS_MB=0` |
| Quadros/seg (mediana / p10) | 16 / 15 | 15 / 12 (sessão curta, travadas só ao carregar) |
| Segundos com quadro ≥1 s | 0.8% | 1.0% |
| Placa / shared / commit | 8.6 / 2.6 / 21.4 GB | 8.5 / 3.2 / 21.7 GB |
| Relato | "não notei bugs, personagem normal, jogo bem fluido" | estável; árvores e casas melhores que no FG1 |
| Detalhes | [D1–D4](testes/D1-D4-darner-20261203.md) | [FG1–FG2](testes/FG1-FG2-darner-fsr3-20261203.md) |

Memória virtual de **32–40 GB no SSD** continua obrigatória (ver [abaixo](#memória-virtual-swap-obrigatória-em-16-gib)).

Defeitos que sobraram:

- Pequenas travadas de RAM: o commit chega a ~21 GB num PC com 16 GB.
- Travadas de ~1 s quando o jogo cria pipelines novas ou toca vídeo.
- Na cidade ainda não foi medido com o Darner.

## Como usar (Darner, fora de uso)

O Darner não é mais usado aqui (2026-12-11): o Pit-Stop do repositório não lista mais o `darner.exe`. Para seguir os passos abaixo, use o `scripts/VIctory-Pit-Stop.ps1` do commit `02567d0`.

**Requisitos:**

- Windows 10/11 x64, CPU com AVX2, SSD.
- GPU D3D12 com shader model 6.6 e mesh shaders.
- **Seu próprio dump do jogo.** Nenhum arquivo do jogo vem aqui.

1. **Memória virtual (caso tenha 16gb ram).** Configure o arquivo de paginação como em [Memória virtual](#memória-virtual-swap-obrigatória-em-16-gib) e **reinicie**.
2. **Compile o Darner** (GPL-3). O repositório original `codefloe.com/TrustNo1/Darner` está fora do ar desde 2026-12-03 (404). Use uma cópia do fonte na tag `v2026.12.02.02` (commit `fa84f7e6168c9ec0b8e5245738456d5ddefcd138`):
   ```powershell
   cargo build --release --locked -p darner
   ```
   Precisa do Rust (fixado pelo `rust-toolchain.toml`) e do MSVC Build Tools com Windows SDK. O [`scripts/Compilar-Worktree.ps1`](scripts/Compilar-Worktree.ps1) mostra o ambiente usado aqui. O exe sai em `target\release\darner.exe`. Não use exes de link de chat sem conferir: compile do fonte.
3. **Monte a pasta do jogo.** Ao lado do `game_scarlett_master.exe` do seu dump:
   - copie o `darner.exe`;
   - crie a pasta `VIctory-NVIDIA-data`;
   - copie a configuração escolhida ([D4](config/darner-settings-recomendado.txt) ou [FG2](config/darner-settings-fg.txt)) para `VIctory-NVIDIA-data\darner-settings.txt`;
   - copie [`scripts/VIctory-Pit-Stop.ps1`](scripts/VIctory-Pit-Stop.ps1) e [`scripts/VIctory-Pit-Stop.cmd`](scripts/VIctory-Pit-Stop.cmd) para a mesma pasta.
4. **Abra o `VIctory-Pit-Stop.cmd`** e escolha o build `Darner - darner.exe`.
   - Limite de FPS: **15**.
   - Para FG2: aba "Frame gen e FPS", Frame generation **2X**, tipo **FSR 3**, MFG unlocker **desligado**.
   - Clique em **Jogar**. O launcher grava as opções do menu em `victory-settings.txt` e as copia para o `darner-settings.txt`. As linhas fora do menu (`DARNER_TEXTURE_QUALITY`, `DARNER_TEX_PARK_LESS_MB`) ficam como estão.
   - Na primeira vez com um exe novo, o Pit-Stop oferece compilar os shaders antes (10–15 min). Aceite.
5. **Frame gen (FSR 3):** o Darner usa os arquivos da AMD em `VIctory-NVIDIA-data\amd-fidelityfx`. Se faltarem, ele pergunta se pode baixar do FidelityFX SDK da AMD (ou rode `darner get-fsr`). Confira a assinatura digital da AMD nas DLLs.
6. **Opcional:** LOD menor pelo `settings.xml` do jogo ([`config/settings-xml-lod.md`](config/settings-xml-lod.md)). Ajudou no build anterior (N5) e ainda não foi medido com o Darner.
7. **Antes de jogar:** feche navegador, Discord etc. Jogue no próprio PC: acesso remoto estraga a câmera do mouse e esconde o efeito do FG.

**Para medir uma sessão:** `python scripts\analisar_log_darner.py VIctory-NVIDIA-data\logs\darner-play-<data>.log`. O script mostra quadros/seg, travadas, memória, alvo das texturas, FG e contagens de "no room".

## Versão anterior: L12b (2026-11-29, ~15 fps no campo, sem frame gen)

| | |
|---|---|
| Código | [`Higordelucca/VIctory-NVIDIA`](https://github.com/Higordelucca/VIctory-NVIDIA), branch `main` (commit `b878c6fc`) |
| Configuração | [`config/victory-settings-recomendado.txt`](config/victory-settings-recomendado.txt), inteiro, **incluindo** o bloco final `VICTORY_NEW_BATCH=1`, `VICTORY_MEMORY_NO_WAIT=1`, `VICTORY_CARD_CPU_HEAP=1` |
| Frame gen | **Desligado** (`VICTORY_MENU_FRAMEGEN=0`) |
| Upscaler | DLSS **Balanced**, preset K |
| Perfil | Series S |

Resultado: ~15 fps no campo, ~11 na estrada, ~8 na cidade, com travadas. Defeitos: árvores brancas, rostos de NPC cinza, texturas atrasadas, animais e mapa piscando.

Uso: compilar `cargo build --release --locked -p victory`, copiar `victory.exe` e a configuração para `VIctory-NVIDIA-data\victory-settings.txt`, e rodar com [`scripts/Jogar-VIctory-16gb.cmd`](scripts/Jogar-VIctory-16gb.cmd). Os números foram medidos com o build de diagnóstico (`--profile diag --features diagnostics`).

## Código

- **Atual (melhor):** larp `v1.3.1-rc.3` (commit `e142346`), GPL-3, oficial em `git.larpcity.xyz/larpcity/larp` (antes `github.com/gamingwithhomie/larp`). O servidor tem tags de forks de terceiros com nomes parecidos: use só a linha de releases oficial.
- **Darner:** `v2026.12.04.01` (commit `9b288a7`) + [patch dos menus a 30](patches/darner-menu30.patch); antes `v2026.12.02.02`. Do autor original (TrustNo1), GPL-3. O repositório em codefloe ficou indisponível em 2026-12-03, então guarde uma cópia do fonte.
- **Até 2026-12-01:** [`Higordelucca/VIctory-NVIDIA`](https://github.com/Higordelucca/VIctory-NVIDIA), branch `main`, commit `b878c6fc`. É a base upstream `trustno1-coder/VIctory-NVIDIA` v2026.11.29.04 mais diagnósticos; nos testes o exe aparece como `victory-up-7d5d09c0`.

Nenhum arquivo do jogo está incluso.

## Hardware (máquina de teste)

Todos os testes deste repositório rodaram nesta máquina. Levantado em 2026-12-11.

| Peça | Valor |
|---|---|
| CPU | AMD Ryzen 7 5700X (8 núcleos, 16 threads, 3.4 GHz base) |
| Placa-mãe | MSI B550M PRO-VDH WIFI (MS-7C95), BIOS 2.M0 (2025-03-19) |
| RAM | 16 GiB: 2×8 GB TeamGroup UD4-2666 (DDR4-2666, dual channel) |
| GPU | NVIDIA GeForce RTX 2060 **12 GB**, VBIOS 90.06.6a.00.9a, PCIe 3.0 x16 |
| Driver NVIDIA | 621.47 (32.0.16.2147) |
| Resizable BAR | **não** (BAR1 de 256 MiB): sem GPU upload heaps, por isso o `DARNER_HEAP_TWIN` não liga |
| Monitor | C27M, 1920x1080 a 165 Hz (1440p só por DLDSR nos testes de 2K) |
| SO | Windows 11 Pro 26H2 (build 26300), 64 bits |
| Plano de energia | Alto desempenho |
| Disco do sistema (C:) | SSD SATA Kingston A400 240 GB |
| Disco do jogo (E:) | SSD SATA 480 GB (P4-480), desde 2026-11-29 |
| Ferramentas, builds e pasta do larp (D:) | HD WD Blue 1 TB (WD10EZEX), 7200 rpm |
| Memória virtual | E: 32 768–40 960 MB + C: 4 096–10 240 MB (ver [abaixo](#memória-virtual-swap-obrigatória-em-16-gib)) |

Observações:

- A pasta do larp (`Larp\cache` com os pipelines compilados) fica no HD (D:). As travadas ao entrar em área nova coincidem com gravações nesse cache; mover a pasta para o SSD (via `LARP_ROOT` no Pit-Stop) é um teste ainda não feito.
- Os drivers NVIDIA 616–620 tinham um bug de sombra em degrau que o larp contorna; o 621.47 está fora dessa faixa.
- Placas com menos de 10 GiB de VRAM ativam ajustes automáticos no larp (orçamento de streaming, alias pool) que não valem para esta 2060 de 12 GB.

## Resumo dos resultados (2026-12-03 a 2026-12-10)

Darner pelo log ([`analisar_log_darner.py`](scripts/analisar_log_darner.py), quadros renderizados). larp pelo log ([`analisar_log_larp.py`](scripts/analisar_log_larp.py), fps real do jogo, sem os quadros gerados).

| Teste | Build | O que mudou | fps med / p10 | Resultado |
|---|---|---|---|---|
| FG3 | Darner 02.02 | FG2 + LOD N5 | 15 / 14 | melhor com FG na 02.02 ([detalhes](testes/FG3-FG6-darner-20261203.md)) |
| FG4 | Darner 02.02 | + `DARNER_WATER_LIGHT=1` | 15 / 12 | água bonita; travada de 34 s de RAM na cidade |
| FG5–FG6 | Darner 02.02 / 03.01 | limite 12 + menus a 30 (patch) | — | sem resultado registrado |
| D6 | Darner 04.01 | D4 sem FG | 15 / 13 | mais estável; placa 5.7 GB ([detalhes](testes/D6-V4-T1-darner-v20261204-20261205.md)) |
| FG3' | Darner 04.01 | D6 + FSR 3 2X + mip bias auto-soft | 15 / 13 | 0 quadros ≥1 s |
| V1 / V2 | Darner 04.01 | textura full / 626 Balanced | 13 / 11, 12 / 8 | reprovados: CPU e placa no limite |
| V3–V3b, B0 | Darner 04.01 | sem DOF, nitidez, rota fixa | cidade 13 / 10 | **V3b = melhor Darner** ([config](config/darner-settings-v3b.txt)); nenhuma opção visual muda a estabilidade |
| R1 / V4 / T1 | Darner | config FG4 / park 0 / heap twin | cidade 13 | empate; heap twin precisa de Resizable BAR |
| LARP2 | larp inicial | DLSS 0.5, FSR FG 2X | 16.6 / 6.2 | 6–8k draws 17.7 fps vs 13.3 do V3b, com RT ligado ([detalhes](testes/LARP1-LARP16-larp-20261205-06.md)) |
| LARP3–LARP5 | larp 1.1.6 | wait 8 ms / FG off | 15–20 | FSR FG com ghost e atraso; sem FG "parece travado" |
| LARP6 / LARP9 | larp 1.1.6 / 1.1.8 | MVFG 2X | 16.6 / 13.6, 20.4 / 14.6 | ritmo regular; ghost em volta do personagem = MVFG |
| LARP14 | larp 1.1.10 | `frame_rate=60` + `reflex=boost` | 20.5 / 15.8 | var95 3.8 ms: melhor ritmo |
| LARP16 | larp 1.1.10 | `rt_dynamic_shadows=off` | 15.4 (pesada) | "mais estável, ghost bem menor" |
| LARP18–LARP20 | larp 1.1.12 | 2K, preset K, ultra perf | 15–17 | 2K mais bonito mas trava; K e ultra perf sem ganho ([detalhes](testes/LARP17-LARP28-larp-20261206-10.md)) |
| LARP22–LARP25 | larp 1.2.3 a 1.3.1-rc.1 | 1080p, DLSS 0.667 | 16–18.5 | LARP23 "gráficos perfeitos"; LOD/volumetria/GI baixos sem ganho |
| LARP26 | larp 1.3.1-rc.3 | **XeFG 2X** (OptiScaler) | 16.6 / 14.0 | sem ghost, "parece 60" |
| **LARP26b** | larp 1.3.1-rc.3 | + fakenvapi | 16.1 / 13.2 | **base atual**: atraso menor |
| LARP27 / LARP28 | larp 1.3.1-rc.3 | DLSS 0.77 / 2K DLDSR | 15.6, 15.0 | rejeitados |

## Resumo dos resultados (2026-12-02 a 2026-12-03)

Daqui em diante o objetivo mudou: **estabilidade** (sem quedas) e depois frame gen. Os números do Darner vêm do log ([`scripts/analisar_log_darner.py`](scripts/analisar_log_darner.py)), sem os 2 primeiros minutos.

| Teste | Build | O que mudou | fps med / p10 | Resultado |
|---|---|---|---|---|
| N3 | oficial 12.01.01-test | build oficial + flags L12b | 12 (parado) | −2.3 GB de RAM privada, texturas boas: nova base ([detalhes](testes/N3-N5-oficial-lod-20261202.md)) |
| N4 | oficial | LOD 0.6 no `settings.xml` | cidade 10 | −46% draws parado |
| N5 | oficial | LOD 0.35, grama 0.4 | cidade 14 / 9 | 0% ≤7 fps na cidade pequena |
| S1–S3b | oficial | specular, mip bias, motion blur | 9–11 | cromado piscando não resolvido ([detalhes](testes/S1-S7-visual-estabilidade-20261202.md)) |
| S5 | oficial | DLSS Performance (540) | 9 / 4 | 23% ≤7 fps: quedas são de RAM |
| S6c | oficial | limite 12 | 12 / 4 | ritmo reto, mas travas de até 6.3 s (RAM) |
| S7 | oficial | limite 12 + `TEX_PARK_CARD_MB=10400` | 12 / 9 | ≤7 fps 17% → 4% |
| D1 | Darner | padrões, 540, limite 12 | 13 / 12 | "bem estável" ([detalhes](testes/D1-D4-darner-20261203.md)) |
| D2 | Darner | Balanced 626, limite 30 | 15 / 11 | placa cheia: bugs de textura |
| D3 | Darner | 540, limite 15 | 15 / 13 | melhor, ainda pisca |
| **D4** | Darner | D3 + textura `high` | **16 / 15** | **melhor sem FG** |
| FG1 | Darner | D4 + FSR 3 2X | 15 / 14 | estável, mas o alvo das texturas cai para 6.7 GB: árvores e casas ruins ([detalhes](testes/FG1-FG2-darner-fsr3-20261203.md)) |
| **FG2** | Darner | FG1 + `TEX_PARK_LESS_MB=0` | 15 / 12 | **melhor com FG**: alvo ~9 GB, texturas melhores |

## Resumo dos resultados (2026-11-29)

Mediana da sessão inteira (inclui menus e carregamento). Os testes L2–L5 tinham frame gen e outra fase do jogo, então não dá pra comparar fps diretamente com L6+.

| Teste | O que mudou | fps mediano | p10 | RAM presa (shared) | VRAM |
|---|---|---|---|---|---|
| L6 | SSD, diag, FG 2x | 10 | 4 | ~4.7 GB | ~9.2 GB |
| L7 | janelas na VRAM 2560 MB | 11 | 2 | ~2.2 GB | ~8.3 GB (texturas sem espaço: caras pretas) |
| L8 | FG off, janelas 2048 MB | 11–12 | 8 | ~3.5 GB | ~9.1 GB (texturas nunca sem espaço) |
| L9a | + DLSS preset K | 12 | 9 | ~2.7 GB | ghost menor |
| L9b | + sem REFLECTION ESTIMATE | 12 | 10 | — | ghost e véu iguais |
| L9c | + sem nenhuma estimativa ambient | 11 | 10 | — | ghost e véu iguais, casa preta |
| L10 | perfil recomendado + timeline | 13 | 10 | ~3.4 GB | captura do gargalo de CPU |
| L11 | port pro upstream v2026.11.29.04 | 5 | 2 | ~6.6 GB | interior resolvido; RAM presa dobrou |
| L11b | + `VICTORY_CARD_CPU_HEAP=1` | 9–10 | — | ~3.4 GB | commit do sistema estourou: 183 pipelines sem memória |
| L12 | exe com spans do Codex + **arquivo de paginação 32–40 GB** | 10–13 | — | ~4.3 GB | falhas de pipeline 244 → 4 |
| L12b | igual ao L12, capturas no gameplay | campo 15, cidade 8 | campo 4, cidade 1 | ~3.2–5.4 GB | campo limitado pela GPU, cidade pela memória |
| L13 | + DLSS Performance (540p) | 8 | — | ~4.7 GB | pior que Balanced: rejeitado |
| L14 | medição das tabelas (`CALL_STATS`) | 10 | — | ~4.3 GB | `tables.new` = 128 ms/quadro somados |
| L16a/b | ponto fixo: padrão × tabelas compartilhadas | 13.6 × 14.3 | — | — | compartilhadas 20–50% mais caras por chamada: rejeitado ([detalhes](testes/L14-L16-tabelas.md)) |
| L17 | ponto fixo + frame gen 2x FSR3 | base 10, apresentado 20 | base 8 | ~4.2 GB | ~11.6 GB; piscadas pretas, vidro pixelado, travadas iguais: rejeitado ([detalhes](testes/L17-pontofixo-fg2-20261129-214513.md)) |

Detalhes por teste em [`testes/`](testes/).

## Memória virtual (swap): obrigatória em 16 GiB

**Leia antes de rodar.** O jogo usa muito mais memória do que 16 GiB de RAM:

- A memória privada do processo chega a **24–29 GB** (campo 24, cidade 29).
- Somando o Windows e os outros programas, o sistema pede **~40 GB** de memória reservada (o "commit").

O que não cabe na RAM fica no **arquivo de paginação** (`pagefile.sys`), que é o swap do Windows: um arquivo no disco usado como extensão da RAM.

### Configuração usada

| Disco | Inicial | Máximo |
|---|---|---|
| C: (sistema) | 4 096 MB | 10 240 MB |
| E: (SSD do jogo) | 32 768 MB | 40 960 MB |

Gerenciamento automático **desligado**. Com isso o limite de commit fica em ~53 GB.

### Como configurar

1. Win + R → `SystemPropertiesAdvanced` → **Desempenho: Configurações** → aba **Avançado** → **Memória virtual: Alterar**.
2. Desmarque "Gerenciar automaticamente o tamanho do arquivo de paginação de todas as unidades".
3. Escolha o **SSD** → **Tamanho personalizado** → inicial 32768, máximo 40960 → **Definir**.
4. No C:, deixe um arquivo pequeno (4096–10240) ou o que já estiver lá.
5. OK e **reinicie o PC**. Sem reiniciar o tamanho novo não vale.

Para conferir no PowerShell:

```powershell
Get-CimInstance Win32_PageFileUsage | ft Name,AllocatedBaseSize,CurrentUsage
```

### Por que importa

- **Sem swap suficiente** (L11b, arquivo de 16 GB): o commit bate no limite. O D3D12 não consegue criar pipelines (`0x8007000e`, E_OUTOFMEMORY), ~1 500 draws somem por quadro, e o jogo pode fechar.
- **Com 32–40 GB** (L12): as falhas caíram de 244 para 4 e o pico de commit ficou em 38.8 de 53 GB.

### Cuidados

- **Use SSD, nunca HD.** Quando a RAM enche, o Windows lê do arquivo de paginação o tempo todo (até 10 000–120 000 páginas/s na cidade). Num HD isso trava o jogo.
- **Swap não é RAM.** Ele evita o crash, mas não dá fps. Quando o jogo pagina muito (cidade), o fps cai para 1–8 e aparecem travadas. Mais RAM física (32 GB) é o que resolveria de verdade.
- **Feche programas antes de jogar** (navegador, Discord etc.). Cada GB livre é um GB a menos de paginação.
- O SSD recebe mais escrita com swap pesado. Num SSD moderno isso é aceitável para jogar, mas é um desgaste a mais.

## Configuração recomendada hoje

larp (melhor): [`config/larp/`](config/larp/), ver [Como usar (larp)](#como-usar-larp).

- `LARP_UPSCALER_SCALE=0.667` em 1080p: render 1280x720. 0.5 fica pixelado; 0.77 e 2K custam fps sem resolver.
- `frame_rate=60` e `reflex=boost` no `settings.ini`: sem isso o jogo "parece travado".
- `rt_dynamic_shadows=off`: menos ghost e mais estável.
- `LARP_PIPELINE_WAIT_MS=8`: corta as travadas de pipeline refeito do disco.
- FG: XeFG 2X (OptiScaler) > MVFG (`LARP_FRAME_GENERATOR=mvfg`, ghost em volta do personagem) > FSR.

Darner na `v2026.12.04.01`: [`config/darner-settings-v3b.txt`](config/darner-settings-v3b.txt) (V3b: 540 Performance, limite 15, FSR 3 2X, `DARNER_MIP_BIAS=auto-soft`, `DARNER_NO_DOF=1`), com o patch [`patches/darner-menu30.patch`](patches/darner-menu30.patch) e `DARNER_FRAME_INTERVAL_DRAWS=500` para os menus a 30.

Darner na `v2026.12.02.02`: [`config/darner-settings-recomendado.txt`](config/darner-settings-recomendado.txt) (sem FG) ou [`config/darner-settings-fg.txt`](config/darner-settings-fg.txt) (FSR 3 2X).

- `DARNER_MENU_S_RES=540`: no perfil Series S, é a resolução interna que decide o modo do DLSS (720 Quality, 626 Balanced, 540 Performance). Mudar só `DARNER_MENU_DLSS` não faz nada.
- `DARNER_MENU_FPS=15`: o limite segura o ritmo. Tirar o limite não dá mais fps neste PC, só mais variação.
- `DARNER_TEXTURE_QUALITY=high`: libera ~1.4 GB da placa e acaba com os erros de placa cheia que viravam textura errada e personagem piscando.
- Com FG: `DARNER_TEX_PARK_LESS_MB=0`. Sem isso o Darner desconta o FG duas vezes e deixa as texturas com só 6.7 GB.
- `DARNER_DLSS_PRESET=k`: menos ghost.
- Estimativas ambient ligadas (`DARNER_AMBIENT=0.8`, `DARNER_AMBIENT_SPECULAR=1`, `DARNER_AMBIENT_AIR=1.5`): sem elas os interiores ficam pretos.

O perfil antigo (VIctory-NVIDIA até L12b) está em [`config/victory-settings-recomendado.txt`](config/victory-settings-recomendado.txt).

## O que se sabe

1. **RAM:** só roda com swap grande. Com o Darner o commit fica em ~21–22 GB (antes 25–29). As travadas longas são de RAM: na trava, CPU e GPU ficam paradas enquanto o Windows devolve a memória do jogo lendo do SSD (S6c).
2. **FPS:** ~15 no campo com qualquer build. O limite é o custo por draw (CPU na gravação das command lists) e a GPU. Diminuir a resolução não dá mais fps em área cheia (L13, S5), mas o DLSS Performance deixa folga para um ritmo estável com limite de 15.
3. **Placa cheia = texturas erradas.** Quando a placa passa do alvo ("no room" no log), as texturas atrasam, ficam pretas ou erradas e o personagem pisca (D2). A textura `high` (D4) resolve sem perda visível.
4. **Frame gen (FSR 3 2X) na RTX 2060:**
   - Com limite 15, mostra ~30 e se mantém estável (FG1/FG2).
   - Não aumenta os quadros do jogo, e o atraso nos comandos aumenta.
   - Precisa de `DARNER_TEX_PARK_LESS_MB=0`, senão as texturas grandes ficam de fora.
   - O DLSS Frame Generation não roda na 2060. O "MFG unlocker" é um mod de terceiros, não testado aqui.
5. **Cromado e metal piscando** (build oficial 12.01.01-test): reflexo com RT desligado (`BVH_MISS`) é só ruído, e o denoiser não converge a 8–12 fps. Specular, mip bias e motion blur não resolvem (S1–S3b).
6. **LOD do jogo** pelo `settings.xml` (N5) corta draws e paginação na cidade. O jogo pode regravar o arquivo, então confira os valores antes de testar.
7. **Medir fps sozinho engana.** O tráfego muda a cena de 2k a 7k draws por quadro. Compare µs por draw, ou use sessões longas pelo log (quadros/seg, p10, segundos com quadro ≥1 s).
8. **Shaders antes de jogar:** cada exe novo compila todos os shaders na primeira vez (10–15 min). O Pit-Stop oferece o preload.
9. **Acesso remoto** (Chrome Remote Desktop etc.) estraga o mouse da câmera, porque a ferramenta manda posição absoluta e o Darner recentraliza o cursor. Também perde teclas como Shift e Space. Use o PC, um controle, ou Moonlight/Sunshine ou Steam Remote Play.
10. **Ghost e véu branco em interiores:** resolvidos no upstream (L11). O reflexo fantasma dos carros, que vinha de 3 wave64 não traduzidos, foi corrigido no Darner `v2026.12.02.02`.
11. **Darner: o limite é a CPU por draw.** O preparo do host cresce com os draws (4k = 39 ms, 12k = 112 ms); para 15 fps cabem ~6k. Na mesma faixa de draws nenhuma opção visual mudou o preparo (D6–V4). Compare sempre pela mesma rota e pela mesma faixa de draws.
12. **larp: CPU muito mais leve, GPU no limite.** Preparo de 6–14 ms na mesma faixa. Em 8–10k draws a RTX 2060 fica a 100%: 12–14 fps reais com qualquer config.
13. **Frame gen a 15–20 fps de base:** qualquer FG faz ghost em volta do personagem e do carro. XeFG (via OptiScaler) foi o único sem ghost percebido; FSR é o pior em fps e ritmo.
14. **Números × sensação:** o LARP22 teve os melhores números e foi rejeitado. Reporte o ritmo por quadro (var95, p99 por janela, travadas ≥1 s), não só o fps médio, e decida pelo que quem joga sente.
## Estrutura

- `testes/`: resumo de cada teste.
- `analises/`: análises de gargalo.
- `config/`: perfis do Darner (D4, FG2, V3b), perfil antigo do VIctory-NVIDIA e LOD do `settings.xml`.
  - `config/larp/`: config atual do larp (LARP26b): `larp-extra.env`, linhas alteradas do `settings.ini`, `OptiScaler.ini`, `fakenvapi.ini`.
- `patches/darner-menu30.patch`: menus e vídeos a 30 fps com limite do mundo menor (Darner `frame.rs`).
- `scripts/`:
  - `VIctory-Pit-Stop.ps1` / `.cmd`: launcher (WinForms). Escolhe build e opções do menu, sincroniza com o `darner-settings.txt`, oferece preload de shaders e abre o jogo. Também abre o larp (`Larp\bin\larp.exe`, pasta trocável por `LARP_ROOT`), passando as escolhas como `LARP_*` mais o `larp-extra.env`;
  - `analisar_log_darner.py`: resumo de uma sessão a partir do log do Darner;
  - `prep_por_draws_darner.py`: preparo do host por faixa de draws no log do Darner;
  - `analisar_log_larp.py`: fps real por faixa de draws e ritmo de quadros no log do larp;
  - `Compilar-Darner.ps1`, `Compilar-Larp.ps1`: build release do Darner e do larp com o toolchain local;
  - `Capturar-Sequencia.ps1`: grava uma sequência de quadros da tela quando o jogo está em primeiro plano e em gameplay (sem mexer na janela);
  - `Testar-RAM.ps1`: harness de teste com perfil isolado, monitor e resumo;
  - `Monitorar-Processo.ps1`: só o monitor (RAM, VRAM, paginação, fps do título), para jogos abertos por outro launcher;
  - `Compilar-Worktree.ps1`: build release/diag de qualquer worktree com o toolchain local;
  - `Analisar-FX.py`, `draws_janela.py`, `mem_linhas.py`: fps e draws por quadro a partir dos logs antigos, e tipos de linha de memória do log;
  - `build-*.sh`: build com o toolchain local;
  - `sym.ps1`: simbolização via dbghelp;
  - `tl_self.py`: análise da timeline.
- `prompts/`: prompts usados com o Codex.
