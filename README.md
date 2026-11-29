# VIctory-NVIDIA em 16 GiB de RAM

Diário de testes e ajustes para rodar o VIctory-NVIDIA (camada de compatibilidade Xbox Series → PC, Rust/D3D12) num PC modesto, com foco em RAM, fps e defeitos de textura.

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

Detalhes por teste em [`testes/`](testes/).

## Configuração recomendada hoje

[`config/victory-settings-recomendado.txt`](config/victory-settings-recomendado.txt). Pontos principais:

- `VICTORY_MENU_FRAMEGEN=0`: com frame gen, a linha de espaço pras texturas cai pra 80% da VRAM e aparecem caras pretas e verdes.
- `VICTORY_CARD_WINDOWS_MB=2048`: as janelas de memória do título vão pra VRAM, o que corta ~1–1.5 GB de RAM presa.
- `VICTORY_DLSS_PRESET=k`: menos ghost.
- Estimativas ambient ligadas (`VICTORY_AMBIENT=0.8`, `VICTORY_AMBIENT_SPECULAR=1`, `VICTORY_AMBIENT_AIR=1.5`): sem elas os interiores ficam pretos.

## O que se sabe

1. **RAM:** resolvida o bastante. O SSD acabou com a latência de I/O, e as janelas na VRAM reduziram a RAM presa.
2. **FPS (~12):** o gargalo é a CPU na gravação das command lists (ver [`analises/gargalo-cpu-L10.md`](analises/gargalo-cpu-L10.md)). A GPU fica ociosa.
3. **Ghost e véu branco em interiores:** não vêm das estimativas ambient (L9c). A suspeita é o volumétrico do título com 4 compute shaders wave64 que não traduziam na base antiga.
4. **Tatuagem e rosto colorido, textura piscando:** texturas que o título reescreve na memória sem avisar ("changed after its upload with nothing to tell of it").
5. **A base estava atrasada:** o upstream (`trustno1-coder/VIctory-NVIDIA`) ganhou mais de 2 000 commits desde 28/11, vários sobre esses mesmos problemas. O trabalho segue no branch `local/ram16-up` (port para o upstream).

## Estrutura

- `testes/`: resumo de cada teste (picos, marcos, ocorrências relatadas).
- `analises/`: análises de gargalo.
- `config/`: perfil recomendado.
- `scripts/`:
  - `Testar-RAM.ps1`: harness de teste com perfil isolado, monitor e resumo;
  - `build-*.sh`: build com o toolchain local;
  - `sym.ps1`: simbolização via dbghelp;
  - `tl_self.py`: análise da timeline.
- `prompts/`: prompts usados com o Codex.
