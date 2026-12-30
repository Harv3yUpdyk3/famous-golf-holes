import pickle,io,base64,json,sys,os,zipfile;sys.path.insert(0,'/tmp/g')
from draw import H
PL=dict(sawgrass='FLORIDA',pebble='CALIFORNIA',standrews='SCOTLAND',cypress='CALIFORNIA',troon='SCOTLAND',oakmont='PENN.',carnoustie='SCOTLAND',scottsdale='ARIZONA',portrush='N. IRELAND',harbour='S.CAROLINA',kiawah='S.CAROLINA',whistling='WISCONSIN',nberwick='SCOTLAND',riviera='CALIFORNIA',turnberry='SCOTLAND',rmelbourne='AUSTRALIA',gnational='FRANCE')
TI=dict(sawgrass='TPC Sawgrass',pebble='Pebble Beach',standrews='St Andrews Old Course',cypress='Cypress Point',troon='Royal Troon',oakmont='Oakmont',carnoustie='Carnoustie',scottsdale='TPC Scottsdale',portrush='Royal Portrush',harbour='Harbour Town',kiawah='Kiawah Ocean Course',whistling='Whistling Straits',nberwick='North Berwick',riviera='Riviera',turnberry='Turnberry Ailsa',rmelbourne='Royal Melbourne West',gnational='Le Golf National')
def b(im):
  o=io.BytesIO();im.quantize(48,dither=0).save(o,'PNG',optimize=True);return base64.b64encode(o.getvalue()).decode()
L=[]
for i,r,l in pickle.load(open('/tmp/g/out/holes.pkl','rb')):
  t=H[i];v=r['hole'];pth=[[round(a,1),round(c,1)] for a,c in v['path']];pth[-1]=[v['pin'][0]-.5+.5,v['pin'][1]]
  d=dict(id=f'{t[0]}{t[1]}',title=TI[t[0]],hole=t[1],course=t[2],nickname=t[3],place=PL[t[0]],par=t[4],yards=t[5],w=v['im'].width,h=v['im'].height,path=pth,water=[list(q) for q in v['tw'][:max(0,min(40,len(v['tw'])//12))]],image=b(v['im']),map=b(r['map']['im']) if 'map' in r else '')
  for x in(t[2]+'|'+t[3]).split('|')+[d['place']]:assert len(x)<=10,x
  L.append('    {\n'+''.join(f'        {json.dumps(k)}: {json.dumps(w)},\n' for k,w in d.items())+'    },')
s=open('/tmp/g/template.star').read().replace('#HOLES#','\n'.join(L))
open('/tmp/g/app/famous_golf_holes.star','w').write(s)
open('/tmp/g/app/manifest.yaml','w').write("""---
id: famous-golf-holes
name: Famous Golf Holes
summary: Flyovers of famous holes
desc: Fly over 18 of the most famous golf holes in the world, from the island green at Sawgrass to the Road Hole, drawn from real course maps with par and yardage.
author: Will
fileName: famous_golf_holes.star
packageName: famousgolfholes
recommendedInterval: 5
category: sports
tags:
  - golf
published: '2026-12-30T00:00:00Z'
updated: '2026-12-30T00:00:00Z'
""")
with zipfile.ZipFile('/tmp/g/famous-golf-holes-tronbyt.zip','w',zipfile.ZIP_DEFLATED) as z:
  for f in('famous_golf_holes.star','manifest.yaml'):z.write('/tmp/g/app/'+f,f)
print(len(s))
