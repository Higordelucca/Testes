# S1–S7: defeitos visuais e estabilidade no build oficial (2026-12-02)

Base: N5 (build oficial `v2026.12.01.01-test` + LOD do `settings.xml`), aberto pelo Pit-Stop.

## S1–S3b: cromado piscando

| Teste | Mudança | fps (gameplay) | Resultado |
|---|---|---|---|
| S1 | `VICTORY_AMBIENT_SPECULAR=0` | med 11 | metal continua piscando |
| S2 | `settings.xml`: `manualMipBias` -1.5 → -0.5, `maxTexUpgradesPerFrame` 5 → 15 | med 9, p10 6, 18% ≤7 | pior fps, não resolve: rejeitado |
| S3 | `VICTORY_AMBIENT_SPECULAR=0.5` | med 11, p10 8 | não resolve |
| S3b | S3 + `motionBlur` false, `vSync` 0 | med 10, p10 6 | sem ganho de fps |

- **Causa do pisca:** com RT desligado e `VICTORY_BVH_MISS=1`, todo raio de reflexo erra. O reflexo vira céu ou estimativa, cheio de ruído, e o denoiser e o DLSS não convergem a 8–12 fps em movimento.
- O build oficial `12.01.01-test` descartava 3 shaders compute wave64 em toda sessão (`34992f2b65a789a5`, `7168dd781ca7efb9`, `71883e40620a567a`: "no wave32 lowering for this wave64 program is not supported"). Suspeitos do ghost e do rastro preto nos carros. O Darner `v2026.12.02.02` traduz esses shaders.

## S5–S7: estabilidade

A partir daqui o objetivo mudou: sem quedas primeiro, depois frame gen.

| Teste | Mudança | fps med / p10 | ≤7 fps | quadros ≥1 s | shared med |
|---|---|---|---|---|---|
| S5 | DLSS Performance (`VICTORY_MENU_S_RES=540`) | 9 / 4 | 23% | — | — |
| S6 B | + limite 10 fps | 10 / 7 | 12% | — | — |
| S6c | limite 12 fps (19 min) | 12 / 4 | 17% | 3.5% dos seg | 5.5 GB |
| **S7** | limite 12 + `VICTORY_TEX_PARK_CARD_MB=10400` | **12 / 9** | **4%** | 2.0% | 4.7 GB |

- **Series S:** quem decide o modo do DLSS é `VICTORY_MENU_S_RES` (720 Quality, 626 Balanced, 540 Performance, 360 Ultra Performance). Mudar só `VICTORY_MENU_DLSS` não faz nada.
- **DLSS Performance** não ganha fps em área cheia, porque o custo por draw domina. Mas deixa folga na GPU para o limite de fps segurar o ritmo.
- **Limite de fps** (`VICTORY_MENU_FPS`, e no Pit-Stop as opções 15/12/10): o ritmo fica reto quando o jogo aguenta, mas não resolve as travadas.
- **As travadas longas são de RAM.** Na trava de 6.3 s do S6c a CPU do processo estava em 2–4%, a GPU em 0% e o working set caiu de 8.1 para 6.2 GB. O Windows tirou memória do jogo, e ela volta lendo do SSD.
- **S7:** com o alvo do park em 10 400 MB, mais texturas ficam na placa em vez da RAM (texturas estacionadas na RAM caíram de 4.1 para 1.65 GB). Melhora clara: ≤7 fps de 17% para 4%, p10 de 4 para 9.
- Uma pipeline library de 240 MB salva no meio do jogo gerou um quadro de 8 s (`VICTORY_LIBRARY_STORE_LATER=1` fica como candidato, não testado).
