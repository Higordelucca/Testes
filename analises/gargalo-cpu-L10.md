# Gargalo de CPU: timeline do L10

Captura com `VICTORY_TIMELINE=360+480+600+720,3,<arquivo>` no build diag (`652e9c3b`), em mundo aberto a ~12–13 fps (quadro de ~86 ms). Resumo textual da captura dos 600 s: [`L10-timeline-600s.txt`](L10-timeline-600s.txt).

## Achado principal

O título grava as command lists em ~8 threads de render. Cada uma passa **~55–60 ms por quadro dentro das nossas list calls** (a tradução D3D12 Xbox → PC). A GPU fica ociosa esperando.

Chamadas longas (≥ 50 µs) somadas entre as threads, por quadro. Pilhas simbolizadas com `scripts/sym.ps1`:

| Função | ms/quadro | Chamadas/quadro | Custo por chamada |
|---|---|---|---|
| `list::execute_indirect` → `draw.rs State::execute_indirect` | ~58 | ~260 longas (~600 no total) | ~0.2 ms |
| `list::state::dispatch` | ~17 | ~25 | ~0.6 ms |
| `list::state::dispatch_mesh` | ~8 | ~43 | ~0.2 ms |

Dentro das list calls, por quadro: **59 ms em espera de lock**, 19 ms em "the heap pass: textures" e 10 ms resetando host lists.

## Secundário: thread de submissão

Pelo log comum ("preparing per frame"), a thread de submissão gasta 47 ms dirigindo e 63–70 ms girando a câmera:

- refreshes de cópias: 17–26 ms (5 000–10 000 spans/quadro, 84–89% sem nada novo);
- write watch: ~9 ms;
- cópias na placa: 7–10 ms.

No caminho crítico do quadro, porém, isso conta só ~10–15 ms.

## Próximo passo

1. Port para o upstream, que já traz `VICTORY_NEW_BATCH`, `VICTORY_MEMORY_NO_WAIT`, root signatures deduplicadas e uploads de plano pulados.
2. Nova captura (L11).
3. Se o custo por desenho continuar alto: sub-spans dentro de `State::execute_indirect`/`draw`/`dispatch` e nos locks, e então otimizar.
