import struct
from PIL import Image,ImageDraw,ImageFont,ImageFilter
import math as m,numpy as np
S=3
def pt(cx,r,a):
 a=m.radians(a);return cx+r*m.cos(a),342+r*m.sin(a)
def arc(c,r,a,b):
 return [pt(c,r,v) for v in np.linspace(a,b,int((b-a)*2)+2)]
def xy(p):return [(round(x*S),round(y*S)) for x,y in p]
def line(p,col='#d7f4ff',w=1):
 d.line(xy(p),fill=col,width=round(w*S),joint='curve')
def ring(x,y,r,col,w=1):
 d.ellipse(((x-r)*S,(y-r)*S,(x+r)*S,(y+r)*S),outline=col,width=round(w*S))
def label(x,y,t,size=11,col='white'):
 f=ImageFont.truetype('font/Montserrat_400Regular.ttf',size*S)
 widths=[f.getlength(ch) + S*2 for ch in t]
 pos=x*S-sum(widths)/2+S
 for ch,w in zip(t,widths):
  d.text((pos,y*S),ch,font=f,anchor='lm',fill=col);pos+=w
def icon(x,y,k):
 def l(*a):line([(x+i,y+j) for i,j in a],'#effcff',1.65)
 def box(a,b,c,e):l((a,b),(c,b),(c,e),(a,e),(a,b))
 def o(i,j,r):ring(x+i,y+j,r,'#effcff',1.6)
 if k==0:l((-16,12),(-16,-12),(-5,-12),(0,-7),(16,-7),(16,12),(-16,12))
 if k==1:
  l((-6,6),(-13,6),(-13,-15),(4,-15),(4,-9));l((-6,14),(-6,-8),(6,-8),(13,-1),(13,14),(-6,14));l((6,-8),(6,-1),(13,-1))
 if k==2:
  l((-6,-12),(-12,-12),(-12,14),(12,14),(12,-12),(6,-12));box(-6,-15,6,-9)
  for j in [-3,2,7]:l((-7,j),(6,j))
 if k==3:o(-9,10,5);o(9,10,5);l((-6,6),(12,-15));l((6,6),(-12,-15))
 if k==4:box(-14,-14,14,14);box(-8,-14,7,-4);box(-9,3,9,14);l((3,-14),(3,-5))
 if k==5:
  l((-6,-13),(-15,-5),(-6,3));l((-15,-5),(5,-5));line([(x+5+9*m.cos(a),y+4+9*m.sin(a)) for a in np.linspace(-m.pi/2,m.pi/2,40)],'white',1.6);l((5,13),(-4,13))
 if k==6:o(-4,-4,11);l((3,3),(15,15))
 if k==7:
  o(0,0,6);l(*[((16 if i%4 in [1,2] else 12)*m.cos(i*m.pi/16),(16 if i%4 in [1,2] else 12)*m.sin(i*m.pi/16)) for i in range(33)])
 if k==8:l((-14,-7),(-14,-13),(14,-13),(14,-7));l((0,-13),(0,14));l((-6,14),(6,14))
 if k==9:
  for i in range(5):l((-15,i*6-12),(15 if i<2 else 1,i*6-12))
  l((5,12),(11,-1),(17,12));l((8,7),(14,7))
 if k==10:
  for i in [-1,1]:
   for j in [-1,1]:l((i*7,j*15),(i*15,j*15),(i*15,j*7))
  l((-7,0),(7,0));l((0,-7),(0,7))
 if k==11:
  for off in [-7,7]:
   p=[]
   for mid,start in [(4,-90),(-4,90)]:
    for a in np.linspace(start,start+180,40):
     u=mid+off+6*m.cos(m.radians(a));v=6*m.sin(m.radians(a));p.append((.707*(u+v),.707*(v-u)))
   l(*(p+p[:1]))
names=['OPEN','COPY','PASTE','CUT','SAVE','UNDO','ZOOM','SETTINGS','PLAIN TEXT','FORMATTED','IN PLACE','AS LINK']
def render(fan,sel):
 global d
 W=768;H=684;c=408 if fan else 248
 im=Image.new('RGBA',(W*S,H*S));d=ImageDraw.Draw(im)
 outer=324 if fan else 226;inner=135 if fan else 105
 for i in range(4 if fan else 8):
  a=(-60+i*40) if fan else -90+i*45
  half=19.7 if fan else 22.05
  lo=a-half;hi=a+half
  hot=i==sel
  if sel>=0 and not hot: continue
  poly=arc(c,outer,lo,hi)+arc(c,inner,lo,hi)[::-1]
  d.polygon(xy(poly),fill=('#085465ec' if hot else '#0c252fef' if fan else '#0a1922dc'))
  for j in range(0,40,2):
   v=(1-j/40)**3
   line(arc(c,outer-j-1,lo,hi),tuple(int(a+b*v) for a,b in zip((8,84,101,236) if hot else (12,37,47,239) if fan else (10,25,34,220),(18,100,95,14) if hot else (16,26,29,6))),2.1)
  line(poly+[poly[0]],'#9affff' if hot else '#69909e' if fan else '#536d79',.8)
  line(arc(c,outer-19,lo+2,hi-2),'#75d0d5' if hot else '#496473',.55)
  line(arc(c,inner+15,lo+4,hi-4),'#39616e' if hot else '#263e49',.55)
  for j in range(-8,9):
   t=a+j*2;line([pt(c,outer-21,t),pt(c,outer-(27 if j%4==0 else 24),t)],'#b9eef7' if j%4==0 else '#64909c',.75)
  if hot:line(arc(c,outer,lo+.4,hi-.4),'#7dffff',2.4)
  x,y=pt(c,225 if fan else 162,a)
  icon(x,y-10,i+8*fan);label(x,y+21,names[i+8*fan],11 if fan else 10)
 if sel>=0: return im
 if fan:
  label(509,342,'BACK',9);line([(484,337),(479,342),(484,347)],'white',1.5)
 else:
  for i in range(4):line(arc(248,34,6+90*i,84+90*i),'#b2cfd8',.8)
  line([(242,342),(254,342)]);line([(248,336),(248,348)])
 im=im.resize((W,H),Image.Resampling.LANCZOS)
 glow=Image.new('RGBA',im.size);g=ImageDraw.Draw(glow)
 if sel>=0:
  a=-60+sel*40 if fan else -90+sel*45
  g.line(arc(c,outer,a-18,a+18),fill='#00ffff',width=5)
 glow=glow.filter(ImageFilter.GaussianBlur(6))
 return Image.alpha_composite(im,glow)

def pixels(im):
 ar=np.array(im,dtype='uint16');ar[:,:,:3]=(ar[:,:,:3]*ar[:,:,3:]+127)//255
 return ar[:,:,[2,1,0,3]].astype('uint8').tobytes()
bases=[render(i,-1) for i in [0,1]]
with open('candidate.dat','wb') as out:
 for im in bases:out.write(pixels(im))
 for k in range(12):
  f=int(k>=8);i=k%8;c=408 if f else 248
  a=-60+i*40 if f else -90+i*45
  radius=324 if f else 226
  hw=19.7 if f else 22.05
  raw=render(f,i)
  l,t,r,b=raw.getbbox()
  x=max(0,min(448,round((l+r)/6)-160));y=max(0,min(364,round((t+b)/6)-160))
  out.write(struct.pack('<ii',x,y))
  tile=bases[f].crop((x,y,x+320,y+320))
  for j in range(24):
   p=j/23
   scale=1+.125*p
   cx,cy=pt(c,radius,a)
   layer=raw.transform((320*S,320*S),Image.Transform.AFFINE,(1/scale,0,(x/scale+cx*(1-1/scale))*S,0,1/scale,(y/scale+cy*(1-1/scale))*S),Image.Resampling.BICUBIC).resize((320,320),Image.Resampling.LANCZOS)
   R,G,B,A=layer.split();A=A.point(lambda z:min(255,z*1.10))
   layer=Image.merge('RGBA',(R,G.point(lambda z:z*(.62+.72*p)),B.point(lambda z:z*(.70+.58*p)),A))
   frame=Image.alpha_composite(tile,layer)
   glow=Image.new('RGBA',frame.size);g=ImageDraw.Draw(glow)
   span=2+(hw-2)*p
   path=[(u-x,v-y) for u,v in arc(c,radius,a-span,a+span)]
   g.line(path,(0,255,255,round(75+180*p)),width=round(4+10*p))
   frame=Image.alpha_composite(frame,glow.filter(ImageFilter.GaussianBlur(4+4*p)))
   ImageDraw.Draw(frame).line(path,(184,255,255,255),width=round(1+3*p))
   out.write(pixels(frame))
