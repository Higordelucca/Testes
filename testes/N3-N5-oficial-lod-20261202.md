# N3–N5: build oficial v2026.12.01.01-test e LOD do jogo (2026-12-02)

Base: build oficial `v2026.12.01.01-test` (sha256 `8A3D250AC97AEC235950368E0F4C26994A94333A5E7EB1A95DE54756F1A41A51`), aberto pelo Pit-Stop, com a configuração do L12b (`VICTORY_NEW_BATCH=1`, `VICTORY_MEMORY_NO_WAIT=1`, `VICTORY_CARD_CPU_HEAP=1`) e `VICTORY_KEEP_OLD_SHADERS=1`. Ponto fixo = save do slot 2, parado.

## N3: build oficial no lugar do nosso

| | N1 (nosso `up-7d5d09c0` release) | N3 (oficial 12.01.01-test) |
|---|---|---|
| fps (parado) | 10 | 12 (mín. 9) |
| ms por quadro | 99 | 84 |
| draws por quadro | 6.5k | 5.6k |
| µs por draw | 15.2 | ~14.7 |
| memória privada | 23.1 GB | 20.8 GB |
| shared (RAM presa pela placa) | 3.9 GB | 3.1 GB |
| GPU | 68% | 87% |

Custo por draw empatado, mas 2.3 GB a menos de RAM privada e texturas boas. **Aceito como nova base.**

## N4 e N5: LOD pelo `settings.xml` do jogo

O jogo lê o próprio `settings.xml` (`VIctory-NVIDIA-data\data\7952987A\storage\settings\settings.xml`, bloco `<advancedGraphics>`). Reduzir o LOD corta draws, e o gargalo é o custo por draw.

| | lodScale | grassLod | smallCullThreshold | vehicleLodBias |
|---|---|---|---|---|
| original | 1.0 | 0.8 | 1.0 | 0.0 |
| N4 | 0.6 | 0.8 | 2.5 | 0.5 |
| N5 | **0.35** | **0.4** | **2.5** | **0.0** |

| | parado | cidade pequena (dirigindo) | rodovia |
|---|---|---|---|
| N3 | 12 fps, 5.6k draws | — | — |
| N4 | 14–16 fps, 3.0k draws | med 10, 12% ≤7 fps, pagein 5.8k/s, priv. máx 23.8 GB | — |
| N5 | 14 fps, 4.6k draws, GPU 88% | **med 14, p10 9, 0% ≤7 fps**, pagein 1.0k/s, priv. máx 21.7 GB | med 10, 6.6k draws, pagein 6.3k/s, priv. 25 GB |

- N5: "jogabilidade boa, engasgos mas mais estável". Texturas boas.
- Na rodovia a visão longa dobra os draws e o jogo volta a paginar.
- Cromados piscando em movimento não vêm do LOD (continua com `vehicleLodBias` 0). Ver S1–S3.
- **N5 aceito.** Os valores estão em [`config/settings-xml-lod.md`](../config/settings-xml-lod.md).

> **Atenção:** o jogo pode regravar o `settings.xml` quando se mexe nas opções gráficas dentro dele. No PC de teste ele voltou aos valores originais em 2026-12-02 às 17:28. Os testes S7, D e FG rodaram com o LOD original. Confira o arquivo antes de testar.
