# H1: `VICTORY_HOST_FLOAT` portado do foxhound (2026-12-01)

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

## Teste no jogo

**Configuração:**

- exe novo, com o perfil do N1 (`NEW_BATCH`, `MEMORY_NO_WAIT`, `CARD_CPU_HEAP`);
- lançado pelo Pit-Stop, com preload feito antes;
- ponto fixo (slot 2), parado das 15:32 às 15:36 (local);
- log: `victory-nvidia-play-20261201-182451-20760.log`.

| Teste | fps (mediana) | ms/quadro | draws/quadro | µs por draw | GPU | Privada | Livre | Leitura de páginas | VRAM ded. / shared |
|---|---|---|---|---|---|---|---|---|---|
| H1 | 14 | 73 | 2 100 | 33.5 | 63% | 22.2 GB | 0.5 GB | 0.6k/s (pico 58k/s) | 8.56 / 2.79 GB |
| N1 | 10 | 99 | 6 530 | 15.2 | 68% | 23.1 GB | 1.2 GB | 0.9k/s | 8.57 / 3.86 GB |

### Resultado: inconclusivo

- **O fps maior não é ganho:** a cena tinha 2.1k draws por quadro, contra 6.5k no N1, porque teve menos tráfego.
- **O µs por draw maior também não é perda:** com poucos draws, os custos que existem em todo quadro pesam mais na conta. O N1 tem só 1 amostra na faixa de 2k draws (84.7 ms), pouco para comparar.
- **O quadro estava limitado por CPU e paginação, não pela GPU** (GPU em 63%, 0.5 GB de RAM livre). Como o `HOST_FLOAT` só reduz tempo de GPU, ele não tinha como aparecer aqui.
- **Próximo passo:** comparar por replay (`victory replay`). É a mesma captura rodada nos dois exes, medindo o tempo de GPU por shader, sem depender de tráfego nem de RAM. Foi assim que o autor do foxhound mediu.

### Travamento em ~0 fps ao entrar no jogo

Do quadro 1 024 ao 2 048 passaram 7 minutos (18:25:34 a 18:32:39 UTC), mesmo com o preload feito.

**Causa:**

1. O preload só prepara a lista inicial do jogo (4 713 pipelines). Os pipelines que o jogo pede ao carregar o save são criados dentro do jogo.
2. Ao carregar o save, a memória usada pulou de 11 para 19 GB em 15 s, e sobraram ~1.6 GB de RAM livre.
3. Com isso, o memory guard (`VICTORY_MEMORY_FLOOR_MB`) passou a adiar a criação dos pipelines. Os draws que dependem deles ficam de fora até que sejam criados.
4. Além disso, 35 pipelines falharam no driver por falta de memória (`0x8007000E`).

Mesmo exe, primeira vez que rodou (17:02 UTC) comparado com agora:

| | 17:02 | agora |
|---|---|---|
| Lista inicial de pipelines | 4 265 em 352 ms | 3 400 em 3 580 ms |
| Carregar 1 pipeline do cache | 10 ms | 52 ms |
| Criar 1 pipeline novo | 316 ms | 3 524 ms |
| Falhas por falta de memória | 8 | 35 |

Não é efeito do `HOST_FLOAT`: o mesmo exe abriu rápido às 17:02. O que mudou foi a RAM livre.

O cache de shaders do driver (`%LOCALAPPDATA%\NVIDIA\DXCache`) está com 49.5 GB, com arquivos desde setembro. Ele não está sendo apagado, então não é essa a causa.

**Ideia de correção:** fazer o preload preparar também os pipelines que o jogo pede ao carregar o save, e não só a lista inicial.
