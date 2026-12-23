from forge import *
from math import sin, cos, pi, radians as R
C=[(70,40,190),(112,92,246),(150,190,255),(236,250,255)]; D=[(46,22,140),(92,58,226),(128,140,255),(190,226,255)]; O=[(20,10,60),(44,20,110),(70,40,170)]
G=[(235,255,255),(120,255,240),(40,220,240)]
m=Modele('''
corps = B(0,0.0,0.52,0.40,0.36,0.36) | smooth_add(T([(0,0.0,0.46),(0,0.05,0.30),(0.02,0.16,0.16),(0.06,0.32,0.10),(0.08,0.44,0.16)], 0.17, [1,0.86,0.6,0.32,0.08]), 0.08, voxel_size=0.018) | smooth_add(B(0,0.0,0.74,0.48,0.44,0.46), 0.07, voxel_size=0.018) | decimate(faces=1200) | smooth(80)
visage = BR(0,-0.07,0.73,0.47,0.40,0.42,6,0,0) | smooth(80)
'''+''.join(f'''
{n} = T([({s*.17},-0.02,0.53),({s*.30},-0.06,0.47),({s*.36},-0.18,0.46)], 0.075, [0.9,0.85,1.15], 14) | smooth(80)
main{n} = B({s*.362},-0.215,0.46,0.15,0.15,0.13,16) | smooth(80)
''' for n,s in(('armL',1),('armR',-1))))
m.base('corps','body',D[:3]); m.base('visage','body',O)
# visage : yeux lumineux en amande, bouche en croissant
for s in(1,-1):
    p,n=m.hit('visage',(s*.1,-1,.755),(0,1,0)); d=V(s*.9,.3,.52)
    q=p-unit(d-n*(d@n))*.085
    m.meche('body',q-n*.004,d,n,.19,.12,.03,[(60,30,170),(90,60,230)],0,cote=.1*s)
    m.meche('body',q+unit(d)*.018+n*.004,d,n,.152,.084,.03,G[::-1],0,glow=1,cote=.1*s)
    m.meche('body',q+unit(d)*.045+n*.013,d,n,.06,.034,.016,[(255,255,255)]*2,0,glow=1)
for k in range(5):
    x=(k-2)*.04; p,n=m.hit('visage',(x,-1,.63+.02*abs(k-2)**1.3*.5),(0,1,0)); m.meche('body',p-n*.004+V(0,0,.014),(0,0,-1),n,.062-.008*abs(k-2)+(.014 if abs(k-2)==1 else 0),.042,.016,G,0,forme='fine',glow=1)
# capuche de flammes : bord court autour du visage, puis grandes langues tirées vers le haut et l'arrière
W_=[(120,120,250),(180,214,255),(240,252,255),(255,255,255)]
for r,(dy,L,W,st) in enumerate(((-.62,.15,.12,18),(-.12,.23,.14,20),(.42,.27,.16,24),(1.1,.26,.17,28))):
    for a in range(-170,171,st):
        a=R(a+(st/2 if r%2 else 0)); d=V(sin(a),0,cos(a)); h=m.out('corps',(0,0,.74),d+V(0,dy,0))
        if h is None: continue
        up=max(0,cos(a)); m.meche('body',h[0]-h[1]*.025,d*(.5-.3*up)+V(-sin(a)*.25*up,.75-.25*up,1.25*up**1.2-.1),h[1]+V(0,-.2,0),L*(1+.55*up),W,.055,[W_,C,W_,C][r],.12,dos=r<3)
for x,L,t in((0,.36,0),(.06,.28,.25),(-.06,.28,-.25)):
    h=m.out('corps',(x,.02,.74),(x,0,1)); m.meche('body',h[0]-V(0,0,.05),(t*.5,.45,1),(0,-1,.4),L,.16,.1,W_,-.12,dos=True)
# corps : voiles en couches, puis traîne qui s'enroule vers l'arrière
for r,(c,n,L,ax) in enumerate((((0,.38,.13),6,.17,(.3,1,.35)),((.05,.27,.115),7,.2,(.3,1,-.1)),((.02,.17,.16),8,.22,(.1,.8,-.55)),((0,.09,.24),9,.22,(0,.4,-1)),((0,.03,.33),11,.21,(0,.12,-1)),((0,0,.42),12,.2,(0,0,-1)),((0,0,.51),12,.19,(0,0,-1)))):
    ax=unit(V(*ax)); u=unit(np.cross(ax,V(1,0,0))); v=np.cross(ax,u)
    m.rang('body','corps',c,[2*pi*(k+.5*(r%2))/n for k in range(n)],lambda a:u*cos(a)+v*sin(a),lambda a:ax+(u*cos(a)+v*sin(a))*.3,L,.14 if r>1 else .1,.05,[C,D][r%2],.1)
for n,s in(('armL',1),('armR',-1)):
    m.base(n,n,D[1:],axis=1); m.base('main'+n,n,O[1:]+[(110,90,230)])
    for r in range(3):
        c=[V(s*.24,-.04,.50),V(s*.31,-.08,.465),V(s*.355,-.15,.46)][r]; T_=unit([V(s*.9,-.2,-.35),V(s*.7,-.6,-.2),V(s*.2,-1,0)][r]); u=unit(np.cross(T_,V(0,0,1))); v=np.cross(u,T_)
        for k in range(7):
            a=2*pi*(k+.5*(r%2))/7; d=u*cos(a)+v*sin(a); m.meche(n,c+d*.055,-T_*.8+d*.45,d,.15,.085,.035,[C,D,C][r],.05)
    for k in(-1,0,1): m.meche(n,(s*.362+k*.042,-.265,.462),(k*.25,-1,-.12),(0,0,1),.14,.052,.05,G[::-1],-.35,forme='fine',glow=1)
    m.meche(n,(s*.31,-.23,.462),(-s*.7,-1,.1),(0,0,1),.1,.045,.045,G[::-1],-.3,forme='fine',glow=1)
print('fantome',m.tris(),'triangles'); m.json('fantome.json')
