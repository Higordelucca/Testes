import re, sys, collections
# uso: mem_linhas.py <log> [padrao]  -> tipos de linha com memoria, contagem e ultimo exemplo
log = sys.argv[1]
pad = re.compile(sys.argv[2] if len(sys.argv) > 2 else r'(?i)memory|MiB|\bMB\b|\bGB\b|commit|resident')
esc = re.compile(r'\x1b\[[0-9;]*m')
cont = collections.Counter()
ult = {}
with open(log, encoding='utf-8', errors='replace') as f:
    for linha in f:
        s = esc.sub('', linha).rstrip()
        if not pad.search(s):
            continue
        s = re.sub(r'^\S+\s+\w+\s+', '', s)
        chave = re.sub(r'\d+', 'N', s)[:90]
        cont[chave] += 1
        ult[chave] = s
for chave, n in cont.most_common(int(sys.argv[3]) if len(sys.argv) > 3 else 25):
    print(f'{n:6d}  {ult[chave][:260]}')
