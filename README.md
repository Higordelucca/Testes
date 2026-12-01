# VIctory-NVIDIA em 16 GiB de RAM

Diário de testes e ajustes para rodar o VIctory-NVIDIA (camada de compatibilidade Xbox Series → PC, Rust/D3D12) num PC modesto, com foco em RAM, fps e defeitos de textura.

## ⭐ Melhor versão até agora: ~15 fps no campo, sem frame gen (L12b)

Esta é a configuração que recomendamos. Nada do que veio depois (L13–L17, incluindo frame gen) foi melhor.

| | |
|---|---|
| Código | [`Higordelucca/VIctory-NVIDIA`](https://github.com/Higordelucca/VIctory-NVIDIA), branch `main` (commit `b878c6fc`) |
| Configuração | [`config/victory-settings-recomendado.txt`](config/victory-settings-recomendado.txt), inteiro, **incluindo** o bloco final `VICTORY_NEW_BATCH=1`, `VICTORY_MEMORY_NO_WAIT=1`, `VICTORY_CARD_CPU_HEAP=1` |
| Frame gen | **Desligado** (`VICTORY_MENU_FRAMEGEN=0`) |
| Upscaler | DLSS **Balanced**, preset K (Performance foi pior, L13) |
| Perfil | Series S |
| Memória virtual | arquivo de paginação de **32–40 GB no SSD** (obrigatório, ver abaixo) |

Resultado no PC de teste (RTX 2060 12 GB, 16 GiB de RAM):

- **Campo / praia:** ~15 fps, estável.
- **Estrada:** ~11 fps.
- **Cidade:** ~8 fps, com travadas, porque a RAM e a VRAM lotam.

Defeitos que continuam: árvores brancas, rostos de NPC cinza, texturas atrasadas, animais e mapa piscando.

## Como usar

**Requisitos:** Windows 10/11 x64, CPU com AVX2, GPU D3D12 com shader model 6.6 e mesh shaders, **seu próprio dump do jogo** (nenhum arquivo do jogo vem aqui), SSD.

1. **Memória virtual.** Configure o arquivo de paginação como explicado em [Memória virtual](#memória-virtual-swap-obrigatória-em-16-gib) e **reinicie**. Sem isso o jogo fica sem memória e fecha.
2. **Compile o código:**
   ```powershell
   git clone https://github.com/Higordelucca/VIctory-NVIDIA
   cd VIctory-NVIDIA
   cargo build --release --locked -p victory
   ```
   Precisa do Rust (a versão é fixada pelo `rust-toolchain.toml`) e do MSVC Build Tools com Windows SDK. O executável sai em `target\release\victory.exe`.
3. **Monte a pasta do jogo.** Ao lado do `game_scarlett_master.exe` do seu dump:
   - copie o `victory.exe`;
   - crie a pasta `VIctory-NVIDIA-data`;
   - copie [`config/victory-settings-recomendado.txt`](config/victory-settings-recomendado.txt) para `VIctory-NVIDIA-data\victory-settings.txt`;
   - para DLSS: os binários do NVIDIA Streamline em `VIctory-NVIDIA-data\nvidia-sdk\Streamline\bin\x64`.
4. **Rode** com [`scripts/Jogar-VIctory-16gb.cmd`](scripts/Jogar-VIctory-16gb.cmd), colocado na mesma pasta.
   - A primeira vez demora (até ~12 min) enquanto os shaders são preparados. Da segunda em diante, ~1 min até o mundo.
5. **Antes de jogar:** feche navegador, Discord etc. Cada GB livre é menos paginação.

> Os números acima foram medidos com o build de diagnóstico (`--profile diag --features diagnostics`). O build `--release` é o mesmo código sem a instrumentação, e deve ficar igual ou um pouco mais rápido.

## Código

O código usado nos testes (base upstream `trustno1-coder/VIctory-NVIDIA` v2026.11.29.04 + diagnósticos) está em [`Higordelucca/VIctory-NVIDIA`](https://github.com/Higordelucca/VIctory-NVIDIA), branch `main`, commit `b878c6fc`. Nos testes o exe aparece como `victory-up-7d5d09c0`: é o mesmo código, antes de os autores dos commits serem trocados para o e-mail noreply. Build: `cargo build --release --locked -p victory` (diagnósticos: `--profile diag --features diagnostics`). Nenhum arquivo do jogo está incluso: é preciso o próprio dump.

## Hardware

| Peça | Valor |
|---|---|
| GPU | RTX 2060 12 GB |
| RAM | 16 GiB |
| CPU | 16 threads |
| Disco do jogo | SSD (E:) desde 2026-11-29 |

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

### 2026-12-01: foxhound e custo por draw

| Teste | O que mudou | fps mediano | µs por draw | Privada | Resultado |
|---|---|---|---|---|---|
| FX1b/FX2a/FX2b | [foxhound v0.8.2](https://github.com/readmet3xt-lab/foxhound) (outro fork) | ponto fixo 16.8, rota 11.4, cidade 8.5 | ~15.3 | 21–26 GB | empata na rota e na cidade; mínimos melhores (5.7 × 1); água preta e piscadas ([detalhes](testes/FX-foxhound-v082-20261201.md)) |
| N1 | nosso release `up-7d5d09c0` + flags do L12b, ponto fixo | 10 (6.5k draws) | **15.2** | 23.1 GB | base justa: release, sem contadores |
| N2 | N1 + flags do launcher do foxhound | 11 (5.9k draws) | 15.4 | 22.3 GB | sem ganho: rejeitado ([detalhes](testes/N1-N2-flags-foxhound-20261201.md)) |
| H1 | `VICTORY_HOST_FLOAT` portado do foxhound | 14 (2.1k draws) | 33.5 | 22.2 GB | inconclusivo: cena leve, quadro limitado por CPU/paginação; medir por replay. Travou ~5 min na entrada por falta de RAM ao criar pipelines ([detalhes](testes/H1-hostfloat-20261201.md)) |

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

[`config/victory-settings-recomendado.txt`](config/victory-settings-recomendado.txt). Pontos principais:

- `VICTORY_MENU_FRAMEGEN=0`: com frame gen, a linha de espaço pras texturas cai pra 80% da VRAM e aparecem caras pretas e verdes.
- `VICTORY_CARD_WINDOWS_MB=2048`: as janelas de memória do título vão pra VRAM, o que corta ~1–1.5 GB de RAM presa.
- `VICTORY_DLSS_PRESET=k`: menos ghost.
- Estimativas ambient ligadas (`VICTORY_AMBIENT=0.8`, `VICTORY_AMBIENT_SPECULAR=1`, `VICTORY_AMBIENT_AIR=1.5`): sem elas os interiores ficam pretos.

## O que se sabe

1. **RAM:** só roda com swap grande (seção acima). No campo é estável. Na cidade a RAM e a VRAM lotam e o Windows pagina, e aí o fps cai para 1–8.
2. **FPS (base upstream, L12b):** ~15 no campo, ~8 na cidade.
   - Campo: o limite é a GPU. A placa fica ocupada 53 de cada 55 ms, e o trabalho das filas de compute do título roda em série (17–77 ms por quadro que poderiam ir em paralelo).
   - Cidade: o limite é a memória (paginação).
   - Em alguns quadros o limite é a CPU: `record: descriptor tables` 15–32 ms. É o próximo alvo de otimização (L14).
   - Na base antiga (L10), o gargalo era a CPU na gravação das command lists (ver [`analises/gargalo-cpu-L10.md`](analises/gargalo-cpu-L10.md)).
   - Baixar a resolução (DLSS Performance, L13) não ajudou.
   - Frame gen 2x FSR3 (L17) só dobra o número no contador: o jogo de verdade cai para ~10 fps, continua travando e as texturas piscam por falta de VRAM.
3. **Ghost e véu branco em interiores:** resolvidos no upstream (L11). O wave64 folding traduz o volumétrico `CS_TransmissionVolumetrics_VolumePortalsOnly`.
4. **Tatuagem e rosto colorido, textura piscando:** texturas que o título reescreve na memória sem avisar ("changed after its upload with nothing to tell of it").
5. **Defeitos visuais ainda abertos (L12b):** árvores com textura branca, rosto de NPC branco/cinza, texturas carregando tarde, animais e mapa piscando. Pioram com a memória cheia.
6. **Medir fps sozinho engana (2026-12-01).** No mesmo save, o tráfego muda a cena de 2k a 7k draws por quadro. Compare **µs por draw** (ms por quadro ÷ draws). Use sempre o build release como base: o diag com `CALL_STATS` custa ~2.5 µs a mais por draw (L16a 17.7 × N1 15.2).
7. **foxhound × nosso:** o custo por draw é o mesmo (~15 µs), e as flags do launcher dele não mudam nada no nosso exe.
   - Os ~2 GB a menos de memória privada no foxhound são contabilidade. O nosso `CARD_CPU_HEAP` guarda ~3 GB de espelhos como memória privada; o foxhound guarda o mesmo como memória compartilhada com a GPU.
   - O que vale trazer de lá: `VICTORY_HOST_FLOAT` (código, H1) e a atualização de texturas mais barata (`TEXTURE_NO_WAIT`, área do Codex, suspeita das piscadas).
8. **Shaders antes de jogar:** cada exe novo compila todos os shaders na primeira vez (10–15 min de tela preta dentro do jogo). Rode `victory.exe preload "<jogo>"` antes. O launcher local (Pit-Stop) agora faz isso sozinho quando a build é nova.
9. **A base estava atrasada:** o upstream (`trustno1-coder/VIctory-NVIDIA`) ganhou mais de 2 000 commits desde 28/11, vários sobre esses mesmos problemas. O trabalho segue no branch `local/ram16-up` (port para o upstream).

## Estrutura

- `testes/`: resumo de cada teste (picos, marcos, ocorrências relatadas).
- `analises/`: análises de gargalo.
- `config/`: perfil recomendado.
- `scripts/`:
  - `Testar-RAM.ps1`: harness de teste com perfil isolado, monitor e resumo;
  - `Monitorar-Processo.ps1`: só o monitor (RAM, VRAM, paginação, fps do título), para jogos abertos por outro launcher;
  - `Compilar-Worktree.ps1`: build release/diag de qualquer worktree com o toolchain local;
  - `Analisar-FX.py`, `draws_janela.py`, `mem_linhas.py`: fps e draws por quadro a partir dos logs, e tipos de linha de memória do log;
  - `build-*.sh`: build com o toolchain local;
  - `sym.ps1`: simbolização via dbghelp;
  - `tl_self.py`: análise da timeline.
- `prompts/`: prompts usados com o Codex.
