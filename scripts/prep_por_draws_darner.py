"""Preparo do host (CPU) por faixa de draws num log do Darner (darner-play-*.log).

Uso: python prep_por_draws_darner.py <log> [<log> ...]

O preparo cresce com os draws (4k ~40 ms, 6-8k ~55 ms, 12k ~110 ms na RTX 2060 +
Ryzen 5700X). Comparar configuracoes pela mesma faixa evita confundir a cena com
o efeito da mudanca.
"""
import re, sys, statistics as st

for f in sys.argv[1:]:
    rows = []
    for l in open(f, encoding='utf-8', errors='replace'):
        d = re.search(r" ([\d.]+) fps, ([\d.]+) ms/frame \(([\d.]+) preparing.*?(\d+) draws/frame", l)
        if d and int(d.group(4)) > 2000:
            rows.append((float(d.group(3)), int(d.group(4))))
    if not rows:
        continue
    usd = [p * 1000 / d for p, d in rows]
    b = {}
    for p, d in rows:
        b.setdefault(d // 2000 * 2, []).append(p)
    bs = ' '.join(f"{k}-{k+2}k:{st.median(v):.0f}ms(n{len(v)})" for k, v in sorted(b.items()) if len(v) >= 5)
    print(f[-22:-4], f"n={len(rows)} us/draw med {st.median(usd):.1f} | draws med {st.median(d for _, d in rows):.0f} | {bs}")
