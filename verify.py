import numpy as np,struct,zipfile,math,re
from pathlib import Path
src=Path('Radial/Radial.ahk').read_text()
assert src.count('{')==src.count('}')
defs=re.findall(r'^(GRWheel\w+)\(.*\) \{',src,re.M)
assert len(defs)==len(set(defs)) and set(re.findall(r'(GRWheel\w+)\(',src))==set(defs)
with open('Radial/Flight.dat','rb') as f:
 f.seek(4202496)
 for i in range(12):
  assert f.tell()==4202496+i*9830408
  x,y=struct.unpack('<ii',f.read(8))
  assert 0<=x<=448 and 0<=y<=364
  angle=-90+i*45 if i<8 else -60+(i-8)*40
  r=162 if i<8 else 225
  u=round((248 if i<8 else 408)+r*math.cos(math.radians(angle)))-x
  v=round(342+r*math.sin(math.radians(angle)))-y
  vals=[]
  for j in range(24):
   data=np.frombuffer(f.read(409600),dtype='uint8').reshape(320,320,4)
   assert np.all(data[:,:,:3]<=data[:,:,3:]) and data[v,u,3]>190
   vals.append(data[:,:,1].sum())
  assert vals[-1]>vals[0]
  for speed in [1,5,50,350]:
   for step in range(1,500//speed+2):
    if step*speed>(226 if i<8 else 324):
     a=math.degrees(math.atan2(math.sin(math.radians(angle)),math.cos(math.radians(angle))))
     assert (int((a+472.5)//45)%8 if i<8 else int((a+80)//40)+8)==i
     break
 assert f.tell()==122167392 and not f.read()
print('Checked 288 tiles, 12 directions, function declarations and data layout')
