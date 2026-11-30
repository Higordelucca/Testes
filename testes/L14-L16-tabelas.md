# L14–L16: custo das tabelas de descritores e "tabelas compartilhadas"

Exe `victory-up-7d5d09c0-diag`, perfil recomendado + `NEW_BATCH`, `MEMORY_NO_WAIT`, `CARD_CPU_HEAP` + `VICTORY_CALL_STATS=1`.

## L14: onde vai o tempo das tabelas

Por quadro, somando as 5 threads que gravam command lists:

| Etapa | Tempo | Chamadas | Por chamada |
|---|---|---|---|
| `bind.tables` (total) | 202 ms | 13 600 | 14.8 µs |
| `tables.new` (tabela montada do zero) | 128 ms | 12 700 | 10.1 µs |
| `tables.direct` | 48 ms | 13 600 | 3.5 µs |
| `tables.hit` (tabela reaproveitada) | 16 ms | 8 400 | 1.9 µs |
| `execute_indirect` | 187 ms | 6 700 | 27.9 µs |

## L15 e L16: `VICTORY_SHARED_TABLES=1`, `VICTORY_PARK_TABLES=1`, `VICTORY_SAME_TABLES=1`

As três chaves (desligadas por padrão no upstream) deixam as threads usarem a tabela que outra thread já montou no mesmo quadro.

O L15 foi jogado num lugar diferente do L14, então não dava pra comparar. Por isso o L16 usou **ponto fixo**: mesmo save, personagem parado ~2 min, câmera sem mexer ([`scripts/Medir-Parado.ps1`](../scripts/Medir-Parado.ps1)).

| Teste | fps médio | draws/quadro | µs por draw | `bind.tables` µs/chamada |
|---|---|---|---|---|
| L16a (padrão) | 13.6 | 3 900 | 17.7 | 15.1 |
| L16b (tabelas compartilhadas) | 14.3 | 2 200 | 21.7 | 22.5 |

- O fps do L16b só é maior porque a cena teve menos draws. Mesmo parado no mesmo save, o número de draws varia de 2 000 a 7 000 (trânsito, NPCs).
- Por chamada, as tabelas compartilhadas ficaram **20–50% mais caras** (L15: 17.7 contra 14.8 µs; L16b: 22.5 contra 15.1 µs). Provável disputa entre threads.
- No L15 o usuário viu textura de personagem piscando e fps instável.
- **Rejeitado.** Ficam desligadas.

## Método

Compare **µs por draw** e `bind.tables` por chamada, não o fps cru. O fps depende de quantos objetos a cena tem naquele momento.
