"""Resumo de uma sessao do larp a partir do play log (Larp\\logs\\larp-play-*.log).

Uso: python analisar_log_larp.py <log> [<log> ...]

- Janelas de 5 s do host (linha "larp_gpu::host: N fps ..."): so as do mundo
  (>=1500 draws, fps < 45, sem pipeline sendo feito = fila de compilacao vazia).
- fps real (do jogo, sem os quadros gerados pelo FG) por faixa de draws: compare
  configuracoes sempre na mesma faixa, porque a cena muda o numero de draws.
- Ritmo (pacing) pelas linhas "times between presents": var95 = 95o percentil da
  variacao de um quadro para o proximo; % de janelas com p99 > 150 ms; janelas com
  quadro >= 400 ms e >= 1 s.
"""
import re, sys, statistics as st

ANSI = re.compile(r'\x1b\[[0-9;]*m')
HOST = re.compile(r'^(\S+Z)\s+INFO larp_gpu::host: ([\d.]+) fps, ([\d.]+) ms/frame .*?; ([\d.]+) ms on the GPU.*?, (\d+) draws/frame(?:.*?host pipeline \((\d+) being made)?')
PRES = re.compile(r'^(\S+Z)\s+INFO larp_gpu::host: times between presents over (\d+) frames: .*?median ([\d.]+), 95th percentile ([\d.]+), 99th ([\d.]+), longest ([\d.]+); change from one to the next: median ([\d.]+) ms, 95th percentile ([\d.]+)')


def load(path):
    host, pres = [], []
    for line in open(path, encoding='utf-8', errors='replace'):
        line = ANSI.sub('', line)
        m = HOST.match(line)
        if m:
            host.append((m[1], float(m[2]), float(m[4]), int(m[5]), int(m[6] or 0)))
            continue
        m = PRES.match(line)
        if m:
            pres.append((m[1], int(m[2]), float(m[3]), float(m[4]), float(m[5]), float(m[6]), float(m[8])))
    return host, pres


def pct(v, p):
    v = sorted(v)
    return v[min(len(v) - 1, int(p / 100 * len(v)))] if v else float('nan')


for path in sys.argv[1:]:
    host, pres = load(path)
    comp = [h for h in host if h[3] >= 1500 and h[4] > 0]
    world = [h for h in host if h[3] >= 1500 and h[1] < 45 and h[4] == 0]
    print(f'== {path.replace(chr(92), "/").split("/")[-1]}')
    if not world:
        print('  sem janelas de mundo')
        continue
    start = world[0][0]
    print(f'  mundo (sem fila) {start[11:19]}..{world[-1][0][11:19]} UTC; janelas compilando puladas {len(comp)}')
    fps = [h[1] for h in world]
    print(f'  janelas {len(world)} (~{len(world)*5/60:.1f} min): fps med {st.median(fps):.1f} p10 {pct(fps,10):.1f} min {min(fps):.1f}; <13 fps {100*sum(f<13 for f in fps)/len(fps):.1f}%')
    for lo in range(0, 14000, 2000):
        b = [h for h in world if lo <= h[3] < lo + 2000]
        if b:
            print(f'    {lo//1000}-{(lo+2000)//1000}k: n {len(b):3d} fps {st.median([h[1] for h in b]):5.1f} gpu {st.median([h[2] for h in b]):5.1f} ms')
    wp = [p for p in pres if p[2] > 25 and p[0] >= start]
    if wp:
        print(f'  ritmo ({len(wp)} janelas): var95 med {st.median([p[6] for p in wp]):.1f} ms; p99>150 {100*sum(p[4]>150 for p in wp)/len(wp):.1f}%; quadro>=400 {sum(p[5]>=400 for p in wp)}; >=1000 {sum(p[5]>=1000 for p in wp)}')
