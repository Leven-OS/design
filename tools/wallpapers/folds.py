# Wallpaper of silk folds, mint to dark teal: python folds.py output.jpg [width]
import sys, numpy as np
from PIL import Image
out=sys.argv[1]; W=int(sys.argv[2]) if len(sys.argv)>2 else 2560; H=W*9//16
y,x=np.mgrid[0:H,0:W].astype(np.float32); x=x/W*1.7778; y=y/W*1.7778   # height = 1
lin=lambda c:np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
hexa=lambda h:lin(np.array([int(h[i:i+2],16)/255 for i in(0,2,4)]))
def ramp(t,stops):
    p=[s[0] for s in stops]; c=np.array([hexa(s[1]) for s in stops]); t=np.clip(t,0,1)
    return np.stack([np.interp(t,p,c[:,k]) for k in range(3)],-1).astype(np.float32)
img=ramp((x*.55+y*.45)/1.4,[(0,'c9fbe0'),(.45,'a6f3cf'),(1,'7fe0b4')])
def fold(cx,cy,r,breadth,stops,shadow=.5,sx=1.,uh=0.,wave=0.,k=3.,f=0.):
    """Pruh od oblouku dovnitř: ostrá hrana, přechod napříč, stín vržený ven."""
    global img
    a=np.deg2rad(uh); u=(x-cx)*np.cos(a)+(y-cy)*np.sin(a); v=-(x-cx)*np.sin(a)+(y-cy)*np.cos(a)
    d=r-np.hypot(u*sx,v)+wave*np.sin(np.arctan2(v,u*sx)*k+f)      # >0 inside
    ven=np.clip(-d,0,None); img=img*(1-(shadow*np.exp(-(ven/.07))*(d<0))[...,None]*np.array([1.35,.8,.86],np.float32))
    m=np.clip(d*H/1.1+.5,0,1)[...,None]; img=img*(1-m)+ramp(d/breadth,stops)*m
noc=[(0,'6fdcae'),(.02,'2fae7e'),(.10,'0b5a5c'),(.26,'04283c'),(.46,'031a2c'),(.68,'06486a'),(.86,'0d76a8'),(1,'1b9bb4')]
forest=[(0,'9cf0ae'),(.02,'63d88b'),(.16,'22a566'),(.38,'0b6a50'),(.62,'04343a'),(.82,'0a5f57'),(1,'2fb583')]
more=[(0,'5cc4cc'),(.02,'2a93b4'),(.14,'0b5f8c'),(.34,'063a66'),(.6,'03203a'),(.85,'075a63'),(1,'15967c')]
mint=[(0,'dbfde2'),(.02,'c5f9cf'),(.2,'8eebb0'),(.5,'49c98a'),(.8,'148a68'),(1,'0a5a55')]
fold(2.05,1.55,1.72,1.05,noc,sx=.92,uh=18,wave=.035,k=3)
fold(2.30,1.30,1.42,.80,forest,sx=1.05,uh=-14,wave=.03,k=4,f=1)
fold(1.15,2.05,1.36,.70,more,sx=.80,uh=-8,wave=.03,k=3,f=2)
fold(.30,2.10,1.20,.80,mint,sx=.86,uh=14,wave=.02,k=4)
fold(2.25,1.75,1.17,.75,noc,sx=.95,uh=26,wave=.03,k=3,f=.6)
fold(2.45,-.38,.80,.62,more,sx=.9,uh=10,wave=.02,k=3)
def save(img,path):
    img=np.clip(img,0,1); s=np.where(img<=.0031308,img*12.92,1.055*img**(1/2.4)-.055)*255
    s+=np.random.default_rng(1).uniform(-.9,.9,s.shape)                              # noise against banding
    Image.fromarray(np.clip(s,0,255).astype(np.uint8)).save(path,quality=90)
M1=np.array([[.4122214708,.5363325363,.0514459929],[.2119034982,.6806995451,.1073969566],[.0883024619,.2817188376,.6299787005]])
M2=np.array([[.2104542553,.793617785,-.0040720468],[1.9779984951,-2.428592205,.4505937099],[.0259040371,.7827717662,-.808675766]])
if out.endswith('/'):
    import json,pathlib
    colors=json.loads((pathlib.Path(__file__).parents[2]/'docs/specification/tokens.json').read_text('utf8'))['colors']
    lab=np.cbrt(np.clip(img,0,1)@M1.T)@M2.T
    for n,v in colors.items():
        if n[0]=='$' or n=='wallpaper': continue
        h=np.arctan2(lab[...,2],lab[...,1]); c=np.hypot(lab[...,1],lab[...,2])*v[1]; h0=np.deg2rad(162); l=lab.copy()
        d=(h-h0+np.pi)%(2*np.pi)-np.pi                                              # pull complementary hues toward the main one
        h=h0+np.deg2rad(v[0])+d*(1 if v[0]==0 else .32); l[...,1]=c*np.cos(h); l[...,2]=c*np.sin(h)
        save((l@np.linalg.inv(M2).T)**3@np.linalg.inv(M1).T,out+n+'.jpg')
else: save(img,out)
