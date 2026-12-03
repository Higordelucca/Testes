# FG1–FG2: Darner + FSR 3 frame gen 2X (2026-12-03)

Base: D4 (Darner `v2026.12.02.02`, DLSS Performance 540, limite 15, `DARNER_TEXTURE_QUALITY=high`). Frame gen ligado no Pit-Stop: Frame generation **2X**, tipo **FSR 3 (placas antigas)**, MFG unlocker **desligado** (mod de terceiros, nunca testado neste jogo).

- A RTX 2060 não roda o DLSS Frame Generation, só o FSR 3, e o FSR 3 vai só até 2X.
- **O limite de fps vale para os quadros renderizados.** Com limite 15 e FG 2X, saem ~15 quadros do jogo e ~30 na tela. Não é preciso tirar o limite. Sem ele, a base oscila e o FG fica pior.
- O Darner usa os arquivos da AMD em `VIctory-NVIDIA-data\amd-fidelityfx` (`amd_fidelityfx_loader_dx12.dll`, `amd_fidelityfx_framegeneration_dx12.dll`, do FidelityFX SDK, assinados pela AMD). Se faltarem, ele pergunta se pode baixar, ou dá para rodar `darner get-fsr`.
- No log: `FSR 3 frame generation: N presents with it on ...`.

| | D4 (sem FG) | FG1 | FG2 |
|---|---|---|---|
| Mudança | — | FSR 3 2X | FG1 + `DARNER_TEX_PARK_LESS_MB=0` |
| Duração | 13 min | 10.5 min | 6.9 min |
| Quadros renderizados/seg med / p10 | 16 / 15 | 15 / 14 | 15 / 12 |
| Seg com ≤7 quadros | 1.8% | 0.3% | 4.9% |
| Seg com quadro ≥400 ms | 2.2% | 0.5% | 6.1% |
| Seg com quadro ≥1 s | 0.8% | 0.3% | 1.0% |
| Placa med | 8.6 GB | 6.7 GB | 8.5 GB |
| Alvo das texturas na placa (park target) | ~9.9 GB | **6.7 GB** | **8.9–9.0 GB** |
| Texturas na placa | 5.1 GB | 2.85 GB | 3.4 GB (+1.1 GB livre nos blocos) |
| Shared med / commit máx | 2.6 / 21.4 GB | 2.7 / 19.7 GB | 3.2 / 21.7 GB |
| "no room" / WARN | 22 / 263 | 18 / 89 | 48 / 106 |

## FG1: estável, mas árvores e casas com textura ruim

Com o FG ligado desde o início, o Darner (`apps/darner/src/play.rs`) aplica duas reservas pensadas para uma RTX 5070 em 1440p:

- `DARNER_TEXTURE_ROOM_PERCENT=80`: linha de texturas em 80% do orçamento da placa (9.0 de 11.3 GB);
- `DARNER_TEX_PARK_LESS_MB=2300`: tira mais 2.3 GB do alvo do park.

Juntas, elas descontam o custo do FG duas vezes. O alvo cai para 6.7 GB, a placa passa disso e nenhuma textura nova entra. Enquanto isso, 4.3 GB da placa ficam livres. Por isso as texturas grandes (árvores, casas) ficavam ruins.

## FG2: `DARNER_TEX_PARK_LESS_MB=0`

Com a linha acima no `darner-settings.txt`, o alvo volta para ~9 GB, contando o FG. As texturas sobem para 3.4 GB e ainda sobram ~2.5 GB de folga na placa. Não houve "out of VRAM", e o FG ficou ligado o tempo todo, sem falhas.

- As travadas se concentraram no primeiro minuto em jogo, enquanto a placa subia de 7.0 para 8.3 GB (o mundo carregando as texturas). Depois estabilizou.
- Relato (jogado por acesso remoto): árvores e casas "até que sim" melhoraram; estável, "só aquelas engasgadas básicas, provavelmente da RAM".
- **Melhor configuração com FG até agora.** Falta uma sessão longa jogada no próprio PC.
- Se as texturas ainda incomodarem, o próximo passo é `DARNER_TEXTURE_ROOM_PERCENT=86` (alvo ~9.7 GB, ~1.6 GB livres para o FG).

**Configuração:** [`config/darner-settings-fg.txt`](../config/darner-settings-fg.txt).

## Acesso remoto atrapalha o teste

Jogando pelo Chrome Remote Desktop:

- **Câmera do mouse:** a ferramenta manda a posição absoluta do cursor. O Darner recentraliza o cursor a cada leitura (`gameinput.rs`, caminho `MOUSE_MOVE_ABSOLUTE`), e o cliente remoto briga com isso, então a câmera fica ruim.
- **Shift (correr) e Space (pular):** não chegaram ao jogo.
- **Imagem:** o vídeo comprimido e o atraso do remoto escondem o efeito do FG.

Para avaliar FG e controles, jogue no próprio PC, use um controle, ou use uma ferramenta de jogo remoto com mouse relativo (Moonlight com Sunshine, Steam Remote Play).
