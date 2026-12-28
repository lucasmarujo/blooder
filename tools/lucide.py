import re,math,sys,xml.etree.ElementTree as ET
SRC,OUT=sys.argv[1:3]
NAMES="play square rotate-cw trash-2 search box layers hard-drive network settings x chevron-down chevron-right sun moon circle-alert external-link".split()
def cub(p0,p1,p2,p3,out,d=0):
    m=[(3*(p1[i]+p2[i])-p0[i]-p3[i])/4 for i in(0,1)]
    e=math.hypot(*[(p3[i]-3*p2[i]+3*p1[i]-p0[i])*math.sqrt(3)/36 for i in(0,1)])
    if e<.03 or d>4: out.append((p0,tuple(m),p3));return
    l=lambda a,b:((a[0]+b[0])/2,(a[1]+b[1])/2)
    a,b,c=l(p0,p1),l(p1,p2),l(p2,p3);x,y=l(a,b),l(b,c);z=l(x,y)
    cub(p0,a,x,z,out,d+1);cub(z,y,c,p3,out,d+1)
def arc(p,rx,ry,la,sw,q,out):
    if p==q:return
    dx,dy=(p[0]-q[0])/2,(p[1]-q[1])/2
    lam=dx*dx/rx/rx+dy*dy/ry/ry
    if lam>1: rx*=lam**.5;ry*=lam**.5
    k=max(0,(rx*rx*ry*ry-rx*rx*dy*dy-ry*ry*dx*dx)/(rx*rx*dy*dy+ry*ry*dx*dx))**.5*(-1 if la==sw else 1)
    ux,uy=k*rx*dy/ry,-k*ry*dx/rx
    cx,cy=ux+(p[0]+q[0])/2,uy+(p[1]+q[1])/2
    a0=math.atan2((dy-uy)/ry,(dx-ux)/rx);a1=math.atan2((-dy-uy)/ry,(-dx-ux)/rx);d=a1-a0
    if sw and d<0:d+=2*math.pi
    if not sw and d>0:d-=2*math.pi
    n=max(1,math.ceil(abs(d)/(math.pi/4)-1e-6));h=d/n
    pt=lambda t,s=1:(cx+rx*s*math.cos(t),cy+ry*s*math.sin(t))
    for i in range(n):
        t=a0+i*h;out.append((pt(t),pt(t+h/2,1/math.cos(h/2)),pt(t+h)))
def path(d,out):
    tk=[];
    for c,a in re.findall(r'([MmLlHhVvCcAaZz])([^MmLlHhVvCcAaZz]*)',d):
        if c in'Aa':
            v=[];s=a;i=0
            while s.strip(' ,\n'):
                s=s.lstrip(' ,\n');m=re.match(r'[01]' if i%7 in(3,4) else r'[-+]?(\d*\.\d+|\d+\.?)',s);v.append(float(m[0]));s=s[m.end():];i+=1
        else:v=[float(m[0]) for m in re.finditer(r'[-+]?(\d*\.\d+|\d+\.?)',a)]
        tk.append((c,v))
    p=st=(0,0)
    line=lambda a,b:out.append((a,((a[0]+b[0])/2,(a[1]+b[1])/2),b))
    for c,v in tk:
        r=c.islower();C=c.upper()
        if C=='Z':
            if p!=st:line(p,st)
            p=st;continue
        n={'M':2,'L':2,'H':1,'V':1,'C':6,'A':7}[C];assert len(v)%n==0,(d,c,v)
        for i in range(0,len(v),n):
            a=v[i:i+n];o=p if r else(0,0);ab=lambda j:(o[0]+a[j],o[1]+a[j+1])
            if C=='M' and i==0:p=st=ab(0);continue
            if C in'ML':q=ab(0);line(p,q)
            elif C=='H':q=(o[0]+a[0],p[1]);line(p,q)
            elif C=='V':q=(p[0],o[1]+a[0]);line(p,q)
            elif C=='C':q=ab(4);cub(p,ab(0),ab(2),q,out)
            else:q=ab(5);arc(p,a[0],a[1],int(a[3]),int(a[4]),q,out)
            p=q
f=lambda x:('%.2f'%x).replace('-0.00','0.00')
en=[];ar=[];al=[]
for n in NAMES:
    S=[]
    for e in ET.parse(f'{SRC}/{n}.svg').getroot():
        t=e.tag.split('}')[1];g=lambda k,d=0:float(e.get(k,d))
        if t=='path':path(e.get('d'),S)
        elif t=='circle':x,y,r=g('cx'),g('cy'),g('r');path(f'M{x-r} {y}A{r} {r} 0 1 1 {x+r} {y}A{r} {r} 0 1 1 {x-r} {y}',S)
        elif t=='rect':x,y,w,h,r=g('x'),g('y'),g('width'),g('height'),g('rx');path(f'M{x+r} {y}H{x+w-r}A{r} {r} 0 0 1 {x+w} {y+r}V{y+h-r}A{r} {r} 0 0 1 {x+w-r} {y+h}H{x+r}A{r} {r} 0 0 1 {x} {y+h-r}V{y+r}A{r} {r} 0 0 1 {x+r} {y}Z',S)
        elif t=='line':path(f"M{e.get('x1')} {e.get('y1')}L{e.get('x2')} {e.get('y2')}",S)
        else:raise SystemExit(t)
    N=''.join(w.title() for w in n.split('-') if w!='2');en.append(N)
    ar.append(f"        .{N} => ({len(al)}u64, {len(al)+len(S)}u64)");al+=S
o=["namespace app","","@derive(Copy) pub struct Seg { x0: f32, y0: f32, cx: f32, cy: f32, x1: f32, y1: f32 }","","@derive(Copy, Eq, Show) pub enum Icon { "+", ".join(en)+" }","","fn Icon.span(i: Icon) -> (u64, u64) {","    match i {",*ar,"    }","}","",f"const SEGMENTS: [Seg; {len(al)}] = ["]
o+=[f"    Seg {{ x0: {f(a[0])}, y0: {f(a[1])}, cx: {f(b[0])}, cy: {f(b[1])}, x1: {f(c[0])}, y1: {f(c[1])} }}," for a,b,c in al]+["]"]
open(OUT,'w',encoding='utf-8',newline='\n').write('\n'.join(o)+'\n')
