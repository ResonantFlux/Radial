"""Portable model checks using the wheel's actual AHK math expressions."""
import configparser, math, re, json
from pathlib import Path
base = Path(__file__).parent / 'Radial'
wheel, timer = (base/'Radial.ahk').read_text().split('; Integrated timer')
lib = (base/'Vector.ahk').read_text()
for src in (wheel,timer,lib):
    assert src.count('{')==src.count('}')
    assert src.count('(')==src.count(')')
src = '\n'.join((wheel,timer,lib))
assert set(re.findall(r'\b(R[VWT]\w+)\(',src)) == set(re.findall(r'^(R[VWT]\w+)\(.*\) \{',src,re.M))
ini=configparser.ConfigParser(interpolation=None)
ini.read(base/'Radial.ini')
layers=json.loads(re.search(r'w.layers := (.+)',wheel)[1])
assert len(layers)==3
for layer in layers:
    assert len(layer)==8 and layer[3]=='' and len(set(layer))==8
    for cmd in layer:
        assert cmd in ('','Settings','Paste','Timer') or cmd in ini['Default']
def expr(key):
    src=re.search(r'^    '+re.escape(key)+r' := (.+)',wheel,re.M)[1]
    return compile(src.replace('w.angle','(rotation*45)').replace('h.a','angle'),key,'eval')
rel_fn, slot_fn, fan_fn = map(expr,['rel','h.slot','t'])
env={'__builtins__':{},'Mod':math.fmod,'Floor':math.floor}
for rotation in range(8):
    for deg in range(360):
        angle=(deg+180)%360-180
        rel=eval(rel_fn,env,locals())
        slot=eval(slot_fn,env,locals())
        assert slot==1+round((deg+90)/45-rotation)%8
        assert (slot==4)==(abs((deg-45*rotation-45+180)%360-180)<22.5)
    for i in range(4):
        angle=(rotation*45-45+30*i+180)%360-180
        rel=eval(rel_fn,env,locals())
        assert math.floor((eval(fan_fn,env,locals())+60)/30)==i
patterns=re.findall(r'RegExMatch\(val,"([^"]+)"',timer)
for val,want in [('25',1500),('00:05',5),('1:02:03',3723),('99:59:59',359999),('00:60',None),('-1',None),('6000',None)]:
    got=None
    for pattern in patterns:
        if m:=re.fullmatch(pattern,val):
            parts=list(map(int,m.groups()))
            got=parts[0]*60 if len(parts)==1 else sum(n*60**i for i,n in enumerate(reversed(parts)))
            if got>359999: got=None
            break
    assert got==want
print('OK: 2880 bearings, 32 fan positions, 3 layers, timer formats and static references')

assert '#SingleInstance Force' in wheel and 'Timer.ahk' not in wheel
assert 'RTDial' in wheel and 'RTDial' in timer and 'guiName' in lib
assert 'if s.alarm' in timer and 'RTGong()' in timer
assert 'RT.pinned' in timer and 'RTVisibleAtPointer' in timer
import io, wave, base64
wav=base64.b64decode(''.join(re.findall(r'b \.= "([^"]+)"',timer)),validate=True)
with wave.open(io.BytesIO(wav)) as sound:
    assert sound.getnchannels()==1 and sound.getsampwidth()==2
    assert sound.getnframes()==5*sound.getframerate()
assert max(map(len,timer.splitlines()))<8192
assert 'over ? 34.5 : 28.5' in timer and 'GdipResetWorldTransform' in timer
assert 's.x += old.x-next.x' in timer and 's.y += old.y-next.y' in timer
assert 'RTScale(5)' in timer and 'RTScale(-5)' in timer
def buttons(percent):
    r=radius*percent/100+32
    return [(round(r*math.cos(a)),round(r*math.sin(a))) for a in
            [math.radians(-135)+i*58/r for i in (-1,0,1)]]
for radius in (168,180):
    x,y=-700,150
    anchor=buttons(100)[2]
    prev=100
    for pct in list(range(100,201,5))+list(range(200,49,-5))+list(range(50,101,5)):
        b=buttons(pct)
        for i,c in enumerate(b):
            assert abs(math.hypot(*c)-(radius*pct/100+32))<=math.sqrt(0.5)
            assert radius*pct/100+25 < math.hypot(*c) < 432-25
            for other in b[:i]: assert math.dist(c,other)>50
        old=buttons(prev)[2]
        x+=old[0]-b[2][0]
        y+=old[1]-b[2][1]
        assert (x+b[2][0],y+b[2][1])==(-700+anchor[0],150+anchor[1])
        prev=pct
    assert (x,y)==(-700,150)
print('OK: 31 scales, fixed icon centre, nonoverlapping controls, zero round-trip drift')
assert 'dx*dx+dy*dy>=25' in timer and 'if (moved || !RT.shown)' in timer
print('OK: integrated timer, button geometry, drag guard and five-second PCM gong')
assert 'rot := w.angle' in wheel and 'w.angle' in re.search(r'    rel := (.+)',wheel)[1]
curve=expr('ease')
for start,delta in [(315,45),(0,-45),(352.5,7.5),(7.5,-15),(345,135)]:
    frames=[]
    for tick in range(21):
        t=tick/20
        frames.append(start+delta*eval(curve,env,locals()))
    assert frames[0]==start and frames[-1]==start+delta
    assert all((b-a)*delta>0 for a,b in zip(frames,frames[1:]))
    for deg in frames:
        rotation=deg/45
        for i in range(8):
            angle=(deg+45*i-90+180)%360-180
            rel=eval(rel_fn,env,locals())
            assert eval(slot_fn,env,locals())==i+1
print('OK: 105 motion samples, 840 intermediate sector checks and timer references')

assert 'RVDot(s,c.x-24' not in timer and '*0.8*(A_Index=3 ? 0.8 : 1)' in timer
assert 's.finishedAt := RTNow()' in timer and 'sig := flash' in timer
rule=re.search(r'flash := (.+)',timer)[1].replace('s.done','done').replace('&&','and')
for done in (True,False):
    for elapsed in range(6001):
        assert eval(rule,env,locals()) == (done and elapsed<5000 and elapsed//500%2==0)
print('OK: 93 icon centres within pixel rounding, five flashes, no reset flash')

assert 'RVArc(s,177,-90,sweep,5,rim)' in timer and 'RVArc(s,165,-90,angle,5,rim)' in timer
assert 's.extra := Max(0,(sec-1)//3600)' in timer
for sec in range(360000):
    extra=max(0,(sec-1)//3600)
    inner=sec%3600 or (3600 if sec else 0)
    turns=(extra-1)//12 if extra else 0
    sweep=(extra-12*turns)*30
    assert (sweep>0)==(sec>3600) and sweep<=360
    assert inner+3600*(12*turns+sweep//30)==sec
fade=lambda age:min(1,max(0,(abs(age-100)-15)/100))
assert [fade(t) for t in (0,85,100,115,215)]==[.85,0,0,0,1]
print('OK: 360000 durations, both icon radii and press envelope')
