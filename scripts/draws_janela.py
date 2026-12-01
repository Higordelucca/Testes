import re, sys
# uso: draws_janela.py <log> <ini HH:MM:SS UTC> <fim HH:MM:SS UTC>
log, ini, fim = sys.argv[1:4]
esc = re.compile(r'\x1b\[[0-9;]*m')
pat = re.compile(r'T(\d\d:\d\d:\d\d)\.\d+Z.*frame presented.*?frame=(\d+) draws=(\d+)')
pts = []
with open(log, encoding='utf-8', errors='replace') as f:
    for linha in f:
        if 'frame presented' not in linha:
            continue
        m = pat.search(esc.sub('', linha))
        if m:
            pts.append((m.group(1), int(m.group(2)), int(m.group(3))))
dentro = [p for p in pts if ini <= p[0] <= fim]
if len(dentro) < 2:
    print('poucas linhas', len(dentro), 'total', len(pts), pts[-3:] if pts else '')
    sys.exit()
frames = dentro[-1][1] - dentro[0][1]
draws = sum(p[2] for p in dentro[1:])
print(f'linhas={len(dentro)} frames={frames} draws={draws} draws/quadro={draws / max(frames, 1):.0f}')
