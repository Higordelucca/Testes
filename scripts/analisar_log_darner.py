"""Resumo de uma sessão do Darner a partir do log (darner-play-*.log).

Uso:
    python analisar_log_darner.py <log> [--pular 120]

Lê só o log, sem monitor externo:
  - "frame times: N frames, ..., longest X"  (uma linha por segundo)
  - "memory now: committed ..., the card's own ..., the PC's shared with the card ..."
  - "texture park (...): card ... (target ...)"  e  "the texture queue's room: ... MB in texture copies"
  - contagens de "no room", "touched pages", textura repintada, WARN e o FSR 3 frame gen.

--pular: segundos ignorados no começo (menus e carregamento). Padrão 120.
Os números de "quadros/seg" são os quadros que o jogo renderiza (o FG não entra).
"""

import argparse
import re
import statistics
from datetime import datetime

CHAVES = (
    "DARNER_DLSS_MODE", "DARNER_FRAME_INTERVAL_US", "DARNER_TEXTURE_QUALITY",
    "DARNER_FSR_FRAMEGEN", "DARNER_FRAMEGEN_X", "DARNER_TEXTURE_ROOM_PERCENT",
    "DARNER_TEX_PARK_LESS_MB", "DARNER_TEX_PARK_CARD_MB", "DARNER_PAGE_BUFFERS",
)

RE_HORA = re.compile(r"^(\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(?:\.\d+)?)Z")
RE_FRAMES = re.compile(r"frame times: (\d+) frames, .*longest ([\d.]+)")
RE_MEM = re.compile(r"memory now: committed (\d+) MB, the card's own (\d+) MB.*shared with the card (\d+) MB")
RE_PARK = re.compile(r"texture park \(.*card (\d+) MB used of a budget of (\d+) MB \(target (\d+) MB\)")
RE_COPIAS = re.compile(r"(\d+) MB in texture copies")
RE_FG = re.compile(r"FSR 3 frame generation: (\d+) presents with it on.*?(\d+) off")


def hora(linha):
    m = RE_HORA.match(linha)
    if not m:
        return None
    return datetime.fromisoformat(m.group(1)[:26])


def pct(valores, p):
    if not valores:
        return 0
    v = sorted(valores)
    return v[min(len(v) - 1, int(len(v) * p))]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("log")
    ap.add_argument("--pular", type=float, default=120)
    a = ap.parse_args()

    inicio = None
    quadros, maiores = [], []
    commit, placa, shared = [], [], []
    park = None
    copias = None
    fg_on = fg_off = 0
    cont = {"no room": 0, "touched pages": 0, "repintada": 0, "WARN": 0}
    chaves = {}

    with open(a.log, encoding="utf-8", errors="replace") as f:
        for n, linha in enumerate(f):
            if n == 0 and linha.startswith("#"):
                for k in CHAVES:
                    m = re.search(rf"\b{k}=(\S*)", linha)
                    if m:
                        chaves[k] = m.group(1)
                continue
            if " WARN " in linha:
                cont["WARN"] += 1
            if "no room" in linha and "page buffers:" not in linha and "texture park:" not in linha:
                cont["no room"] += 1
            if "touched pages" in linha:
                cont["touched pages"] += 1
            if "changed after its upload" in linha:
                cont["repintada"] += 1
            t = hora(linha)
            if t is None:
                continue
            m = RE_FRAMES.search(linha)
            if m:
                if inicio is None:
                    inicio = t
                if (t - inicio).total_seconds() >= a.pular:
                    quadros.append(int(m.group(1)))
                    maiores.append(float(m.group(2)))
                continue
            if inicio is None or (t - inicio).total_seconds() < a.pular:
                continue
            m = RE_MEM.search(linha)
            if m:
                commit.append(int(m.group(1)))
                placa.append(int(m.group(2)))
                shared.append(int(m.group(3)))
                continue
            m = RE_PARK.search(linha)
            if m:
                park = tuple(int(x) for x in m.groups())
                continue
            if "texture queue's room" in linha:
                m = RE_COPIAS.search(linha)
                if m:
                    copias = int(m.group(1))
                continue
            m = RE_FG.search(linha)
            if m:
                fg_on += int(m.group(1))
                fg_off += int(m.group(2))

    print(f"log: {a.log}")
    for k, v in chaves.items():
        print(f"  {k}={v}")
    n = len(quadros)
    if not n:
        print("sem linhas 'frame times' depois do tempo pulado")
        return
    gb = lambda mb: mb / 1024
    print(f"duracao analisada: {n / 60:.1f} min ({n} s, sem os {a.pular:.0f} s iniciais)")
    print(f"quadros/seg mediana {statistics.median(quadros):.0f}, p10 {pct(quadros, 0.10)}")
    print(f"seg com <=7 quadros: {100 * sum(q <= 7 for q in quadros) / n:.1f}%")
    print(f"seg com quadro >=400 ms: {100 * sum(x >= 400 for x in maiores) / n:.1f}%")
    longos = sum(x >= 1000 for x in maiores)
    print(f"seg com quadro >=1 s: {100 * longos / n:.1f}% ({longos}), maior {max(maiores):.0f} ms")
    if commit:
        print(f"commit max {gb(max(commit)):.1f} GB; placa mediana {gb(statistics.median(placa)):.1f} GB "
              f"(max {gb(max(placa)):.1f}); shared mediana {gb(statistics.median(shared)):.1f} GB "
              f"(max {gb(max(shared)):.1f})")
    if park:
        print(f"texture park (ultima): placa {park[0]} MB de {park[1]} MB, alvo {park[2]} MB")
    if copias is not None:
        print(f"texturas na placa (ultima): {copias} MB")
    if fg_on or fg_off:
        print(f"FSR 3 FG: {fg_on} presents com FG, {fg_off} sem")
    print("contagens (sessao inteira): " + ", ".join(f"{k} {v}" for k, v in cont.items()))


if __name__ == "__main__":
    main()
