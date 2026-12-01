import csv, re, sys, statistics as st
from datetime import datetime, timezone
def num(x):
    try: return float(x.replace(',', '.'))
    except: return None
def load(p):
    with open(p, encoding='utf-8-sig') as f: return list(csv.DictReader(f))
def fpslog(p):
    out=[]
    for line in open(p, encoding='utf-8', errors='replace'):
        m = re.match(r'(\S+Z)\s+INFO victory_gpu::ambient: .*last 10 s: (\d+) frames', line)
        if m: out.append((datetime.fromisoformat(m.group(1).replace('Z','+00:00')), int(m.group(2))/10))
    return out
rows = load(sys.argv[1]); fps = fpslog(sys.argv[2])
run = [r for r in rows if r['modo']=='run' and num(r['private_commit_mib']) and num(r['private_commit_mib'])>8000]
print('amostras jogo', len(run), run[0]['local'], '->', run[-1]['local'])
def s(col, rr=run):
    v=sorted(num(r[col]) for r in rr if num(r[col]) is not None)
    if not v: return col+' -'
    p=lambda q: v[min(len(v)-1,int(q*len(v)))]
    return f"{col:20} min {v[0]:9.0f} p10 {p(.1):9.0f} med {p(.5):9.0f} p90 {p(.9):9.0f} max {v[-1]:9.0f} media {st.mean(v):9.0f}"
for c in ['private_commit_mib','working_set_mib','available_ram_mib','system_commit_mib','pagefile_total_mib','pages_in_per_sec','gpu_3d_pct','proc_cpu_pct','vram_dedicated_mib','vram_shared_mib']: print(s(c))
t0 = datetime.fromisoformat(run[0]['utc']).astimezone(timezone.utc); t1=datetime.fromisoformat(run[-1]['utc']).astimezone(timezone.utc)
f=[v for t,v in fps if t0<=t<=t1]
fs=sorted(f)
print(f"fps(10s) n {len(f)} min {fs[0]} p10 {fs[int(.1*len(fs))]} med {fs[len(fs)//2]} p90 {fs[int(.9*len(fs))]} max {fs[-1]} media {st.mean(f):.1f}")
print('pct janelas <8 fps', round(100*sum(x<8 for x in f)/len(f)), '% ; >=12', round(100*sum(x>=12 for x in f)/len(f)),'%')
# correlation: fps window vs max pagein within it
import bisect
ts=[datetime.fromisoformat(r['utc']).astimezone(timezone.utc) for r in run]
pairs=[]
for t,v in fps:
    if not (t0<=t<=t1): continue
    pin=[num(r['pages_in_per_sec']) for r,tt in zip(run,ts) if 0<=(t-tt).total_seconds()<=10]
    gpu=[num(r['gpu_3d_pct']) for r,tt in zip(run,ts) if 0<=(t-tt).total_seconds()<=10]
    if pin: pairs.append((v,max(pin),st.mean(gpu)))
lo=[p for p in pairs if p[0]<8]; hi=[p for p in pairs if p[0]>=11]
for nome,g in (('fps<8',lo),('fps>=11',hi)):
    if g: print(f"{nome}: n {len(g)} pagein max-medio {st.mean(p[1] for p in g):.0f} gpu3d {st.mean(p[2] for p in g):.0f}%")
# per 5-min blocks
print('blocos 5 min:')
blk={}
for r,tt in zip(run,ts): blk.setdefault(int((tt-t0).total_seconds()//300),[]).append(r)
for k,rr in sorted(blk.items()):
    a=t0.timestamp()+k*300; ff=[v for t,v in fps if a<=t.timestamp()<a+300]
    print(f" {rr[0]['local']} fps med {st.median(ff) if ff else '-':>5} priv {st.median(num(r['private_commit_mib']) for r in rr):7.0f} livre {st.median(num(r['available_ram_mib']) for r in rr):6.0f} pagein med {st.median(num(r['pages_in_per_sec']) for r in rr):6.0f} gpu {st.median(num(r['gpu_3d_pct']) for r in rr):4.0f} vram {st.median(num(r['vram_dedicated_mib']) for r in rr):6.0f}")
