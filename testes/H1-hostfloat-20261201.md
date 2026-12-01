# H1: `VICTORY_HOST_FLOAT` portado do foxhound (2026-12-01, em andamento)

## O que é

Commit [`9b11fac`](https://github.com/readmet3xt-lab/foxhound/commit/9b11fac550b125502e131fd871c2dfeebec5779d) do foxhound (GPL-3.0, a mesma licença do nosso).

Em placas NVIDIA, o tradutor passa a escrever `v_max`/`v_min`/`v_med3` e os produtos legados (`v_mul_legacy` etc.) como uma operação nativa do host. Antes eram 4–7 operações cada.

- Segundo o autor, numa RTX 4070 SUPER: `CS_GatherRaymarchedLocalLightsClassified30` foi de 5.0 para 1.2 ms, `TL_PS_NoDir` de 4.1 para 0.2 ms, e o quadro inteiro de 50.7 para 40.3 ms em 2 de 4 replays.
- `VICTORY_HOST_FLOAT=0` volta à tradução antiga. O cache de shaders é separado pelos bits dessa opção.

## Port

- **Código:** worktree local `VIctory-NVIDIA-hostfloat`, branch `local/hostfloat` = `7d5d09c0` (a mesma base do N1) + `630416d3`. A autoria original fica registrada no commit.
- **Conflitos:** 3 trechos foram ajustados à mão:
  - `indirect::vendor` já existia no nosso código (virou `pub(crate)`);
  - o `host.rs` mantém `VICTORY_HOST_RDNA`;
  - a lista de `pub use` do `emit` era outra.
- **Compilação:** `cargo build --release --locked -p victory` (1.7 min, com `scripts/Compilar-Worktree.ps1`). Exe: `victory-hostfloat-630416d3.exe` (sha256 `361C76345A04DABA…`).
- **Teste do próprio commit na RTX 2060:** `valu_tests::host_forms_give_what_the_spelled_out_ones_give ... ok` (130 s). As formas novas dão o mesmo resultado bit a bit que as antigas.

## A/B planejado

- **H1:** exe novo + perfil do N1 (`NEW_BATCH`, `MEMORY_NO_WAIT`, `CARD_CPU_HEAP`), ponto fixo, parado 2 min, pelo Pit-Stop (com preload).
- **Comparar com o N1:** 15.2 µs por draw, GPU 68%.
- O ganho esperado é no tempo de GPU. No ponto fixo a GPU fica ~70% ocupada, então o efeito deve aparecer mais em cenas pesadas de iluminação (noite, cidade).

_Resultado: pendente._
