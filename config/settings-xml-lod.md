# LOD do jogo pelo `settings.xml` (N5)

Arquivo: `VIctory-NVIDIA-data\data\7952987A\storage\settings\settings.xml`. Ele é criado pelo jogo na primeira vez que o jogo roda.

Feche o jogo, faça uma cópia do arquivo e troque estes valores dentro de `<advancedGraphics>`:

| Chave | Original | N5 |
|---|---|---|
| `lodScale` | 1.0 | `0.350000` |
| `grassLod` | 0.8 | `0.400000` |
| `smallCullThreshold` | 1.0 | `2.500000` |
| `vehicleLodBias` | 0.0 | `0.000000` |

Exemplo:

```xml
<grassLod value="0.400000" />
<lodScale value="0.350000" />
<smallCullThreshold value="2.500000" />
<vehicleLodBias value="0.000000" />
```

- Menos objetos distantes e menos grama significam menos draws por quadro, e o gargalo deste PC é o custo por draw. Na cidade pequena (N5): fps med 14, 0% ≤7 fps, paginação 1.0k/s.
- Não mexa em `manualMipBias` (S2: mais textura por quadro piorou o fps).
- **O jogo pode regravar o arquivo** quando você mexe nas opções gráficas dentro dele. Depois de mexer nas opções, confira se os valores continuam.
- Os testes do Darner (D1–D4, FG1–FG2) rodaram com os valores **originais**, porque o arquivo tinha sido regravado. Ainda falta medir o Darner com o N5.
