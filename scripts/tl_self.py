import json,collections,sys
for f in sys.argv[1:]:
    ev=[e for e in json.load(open(f))['traceEvents'] if e.get('ph')=='X']
    names={}
    by=collections.defaultdict(list)
    for e in ev: by[e['tid']].append(e)
    selft=collections.Counter(); inlist=collections.Counter(); title_list=0.0
    for tid,es in by.items():
        es.sort(key=lambda e:(e['ts'],-e['dur']))
        stack=[]
        for e in es:
            end=e['ts']+e['dur']
            while stack and stack[-1][1]<=e['ts']: stack.pop()
            if stack: selft[stack[-1][0]['name']]-=e['dur']
            selft[e['name']]+=e['dur']
            if any(s[0]['name']=='list calls' for s in stack) and e['name']!='list calls':
                if not any(s[0]['name']==e['name'] for s in stack): inlist[e['name']]+=e['dur']
            if e['name']=='list calls' and not stack: title_list+=e['dur']
            stack.append((e,end))
    span=(max(e['ts']+e['dur'] for e in ev)-min(e['ts'] for e in ev))/3
    print(f, 'list calls total/frame ms', round(title_list/1000/3,1))
    print(' inside list calls, per frame ms:'); [print('   %6.1f %s'%(v/1000/3,k)) for k,v in inlist.most_common(10)]
    print(' self time top, per frame ms:'); [print('   %6.1f %s'%(v/1000/3,k)) for k,v in selft.most_common(14)]
