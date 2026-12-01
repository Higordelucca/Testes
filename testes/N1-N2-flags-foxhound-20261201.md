# N1 / N2: flags do foxhound no nosso exe (2026-12-01)

## As flags do foxhound

O launcher do foxhound liga 42 flags (`prepared.txt`). Conferimos as strings do nosso exe (`victory-up-7d5d09c0`): **todas existem nele**. A única que falta é `VICTORY_HOST_FLOAT`, que é código novo.

O nosso `play` (`apps/victory/src/play.rs`, `SETTINGS`) já liga quase todas, porque vieram do próprio foxhound. Sobram estas diferenças:

| Flag | foxhound | nosso perfil |
|---|---|---|
| `THIN` | 1 | vazio (desligado) |
| `UPLOAD_AHEAD` | 1 | 0 |
| `STORE_BESIDE`, `FAULT_UNLOCKED`, `SUBMIT_SPLIT`, `OFF_LINE`, `ASK_FIRST` | 1 | desligadas |
| `GUARD_HOT` | 50 | desligada |
| `HOST_WAVE` | 32 | padrão |
| `CARD_AWAKE` | 1 | desligada (o próprio upstream mediu que fica mais lento) |
| `TEXTURE_NO_WAIT` | 1 | vazio (texturas: área do Codex, suspeita das piscadas) |
| `TEXTURE_CATCHUP` / `TEXTURE_STAGE_MS` | 0 / 16 | 1 / 24 |

Ficam com o nosso lado: `NEW_BATCH`, `MEMORY_NO_WAIT`, `CARD_CPU_HEAP` (L12b), `CARD_WINDOWS_MB=2048`, `ALLOCATOR_TRIM`, `SLOT_EVICT` etc.

O Pit-Stop só passa `VICTORY_HOME`, e o `play` limpa todas as outras `VICTORY_*`. Então as flags de teste foram colocadas num bloco no fim do `victory-settings.txt`, e depois o arquivo foi restaurado do backup.

## Testes

Os dois testes:

- usaram o build `victory-up-7d5d09c0.exe` (release), lançado pelo Pit-Stop;
- partiram do ponto fixo (save do slot 2), parado por 2 minutos;
- tiveram os shaders preparados antes com `preload`.

| Teste | Perfil | fps (mediana) | draws/quadro | **µs por draw** | Privada | Livre | VRAM ded. / shared | Log |
|---|---|---|---|---|---|---|---|---|
| N1 | perfil + `NEW_BATCH`, `MEMORY_NO_WAIT`, `CARD_CPU_HEAP` | 10 | 6 530 | **15.2** | 23.1 GB | 1.2 GB | 8.6 / 3.9 GB | `victory-nvidia-play-20261201-154250-7132.log` |
| N2 | N1 + `THIN=1`, `UPLOAD_AHEAD=1`, `STORE_BESIDE`, `GUARD_HOT=50`, `FAULT_UNLOCKED`, `SUBMIT_SPLIT`, `OFF_LINE`, `ASK_FIRST` | 11 | 5 870 | **15.4** | 22.3 GB | 0.5 GB | 8.5 / 2.8 GB | `victory-nvidia-play-20261201-161339-21480.log` |
| FX2a (foxhound) | padrão do launcher dele | 16.8 | ~3 900 (log) | **~15.3** | 21.2 GB | ~0.5 GB | 7.4 / 5.5 GB | `foxhound-20261201-113915.log` |
| L16a (antigo) | build **diag** + `CALL_STATS=1` | 13.6 | 3 900 | 17.7 | 23.4 GB | 1.3 GB | 9.5 / 3.0 GB | — |

Os draws do FX2a vêm das linhas `frame presented … draws=` do log: 3 989 074 draws em 1 024 quadros.

## Conclusões

1. **Por draw, o nosso exe e o foxhound custam o mesmo** (~15 µs). O "+24%" do FX2a veio de cena mais leve e de uma base L16a mais lenta (build diag com contadores).
2. **As flags do foxhound não mudam nada no nosso exe** (N2 15.4 × N1 15.2 µs/draw). Rejeitadas.
3. **A diferença de memória é contabilidade, não economia.** No nosso log aparece `CPU mirrors in pageable process memory private_mib=3015`. É o `CARD_CPU_HEAP`, que guarda ~3 GB de espelhos na memória privada. O foxhound guarda o mesmo conteúdo na memória compartilhada com a GPU (shared 5.5 × 2.8 GB).
4. **O que o foxhound ainda faz melhor:**
   - **Atualização de texturas mais barata**: 13.1 ms por quadro para 3.9k draws, contra 26.8 ms para 5.9k no nosso (3.4 × 4.5 µs por draw). Vem do `TEXTURE_NO_WAIT=1`, que é área do Codex e a suspeita das piscadas.
   - **`VICTORY_HOST_FLOAT`**: corta tempo de GPU em shaders de iluminação. Portado no H1.

## Pit-Stop: shaders antes de jogar

O primeiro N1 foi abortado: tela preta por 10+ minutos compilando shaders dentro do jogo.

O cache não é apagado ao trocar de build, mas cada exe novo precisa dos seus próprios shaders. Agora, ao clicar em **Jogar** com uma build que ainda não foi preparada, o Pit-Stop pergunta se deve preparar. Se sim:

1. roda `victory.exe preload` numa janela de console;
2. grava a marca `VIctory-NVIDIA-data\warmed\pitstop-<sha256 do exe>-<versão do driver>.txt`;
3. abre o jogo.

No N1 o preload levou ~4 minutos, porque parte dos shaders já tinha sido compilada na tentativa abortada.
