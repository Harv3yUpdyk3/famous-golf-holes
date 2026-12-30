import sys,io,re,json,requests,pyarrow.parquet as pq,shapely.wkb,time
from concurrent.futures import ThreadPoolExecutor as T
theme,typ=sys.argv[1].split('/')
B='https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com/'
C=dict(sawgrass=(30.198,-81.394),pebble=(36.565,-121.945),standrews=(56.346,-2.812),cypress=(36.580,-121.973),troon=(55.531,-4.645),oakmont=(40.526,-79.827),scottsdale=(33.640,-111.911),whistling=(43.851,-87.735),kiawah=(32.613,-80.02),carnoustie=(56.497,-2.717),portrush=(55.200,-6.635),nberwick=(56.058,-2.735),riviera=(34.049,-118.50),harbour=(32.135,-80.81),rmelbourne=(-37.97,145.03),ballybunion=(52.51,-9.67),merion=(39.998,-75.31),turnberry=(55.32,-4.84),rcd=(54.218,-5.885),valderrama=(36.285,-5.33))
R={k:(lo-.025,la-.016,lo+.025,la+.016) for k,(la,lo) in C.items()}
S=requests.Session();S.mount('https://',requests.adapters.HTTPAdapter(pool_maxsize=32,max_retries=4))
class F(io.RawIOBase):
  def __init__(s,k,n):s.k,s.n,s.p=k,n,0
  def readable(s):return True
  def seekable(s):return True
  def tell(s):return s.p
  def seek(s,o,w=0):s.p=o if w==0 else (s.p+o if w==1 else s.n+o);return s.p
  def read(s,n=-1):
    if n<0:n=s.n-s.p
    if n<=0:return b''
    r=S.get(B+s.k,headers={'Range':f'bytes={s.p}-{s.p+n-1}'},timeout=60);r.raise_for_status();s.p+=len(r.content);return r.content
  def readinto(s,b):
    d=s.read(len(b));b[:len(d)]=d;return len(d)
x=requests.get(B,params={'list-type':2,'prefix':f'release/2026-12-16.0/theme={theme}/type={typ}/'}).text
keys=list(zip(re.findall('<Key>(.*?)</Key>',x),map(int,re.findall('<Size>(.*?)</Size>',x))))
def scan(kn):
  f=pq.ParquetFile(F(*kn));md=f.metadata;ix={md.row_group(0).column(i).path_in_schema:i for i in range(md.num_columns)};o=[]
  for g in range(md.num_row_groups):
    r=md.row_group(g);st=lambda c:r.column(ix['bbox.'+c]).statistics
    a,b,c,d=st('xmin').min,st('ymin').min,st('xmax').max,st('ymax').max
    h=[k for k,q in R.items() if a<=q[2] and c>=q[0] and b<=q[3] and d>=q[1]]
    if h:o.append((kn,g,h))
  return o
def get(j):
  kn,g,h=j;f=pq.ParquetFile(F(*kn))
  cols=[c for c in('id','geometry','bbox','subtype','class','names','source_tags') if c in f.schema_arrow.names]
  t=f.read_row_group(g,columns=cols);o=[];bb=t['bbox'].combine_chunks()
  import numpy as np
  A={c:bb.field(c).to_numpy(zero_copy_only=False) for c in('xmin','ymin','xmax','ymax')}
  for k in h:
    q=R[k]
    for i in np.nonzero((A['xmin']<=q[2])&(A['xmax']>=q[0])&(A['ymin']<=q[3])&(A['ymax']>=q[1]))[0]:
      r=t.slice(int(i),1).to_pylist()[0]
      o.append(dict(course=k,cls=r.get('class'),sub=r.get('subtype'),name=(r.get('names') or {}).get('primary'),tags=dict(r.get('source_tags') or []),wkt=shapely.wkb.loads(r['geometry']).wkt))
  return o
t0=time.time()
with T(24) as p:J=[j for o in p.map(scan,keys) for j in o]
print(typ,len(keys),'files',len(J),'groups',round(time.time()-t0),flush=True)
with T(6) as p:O=[r for o in p.map(get,J) for r in o]
json.dump(O,open(f'out/{typ}.json','w'));print(typ,len(O),round(time.time()-t0))
