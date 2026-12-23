from forge import *
from math import sin, cos, pi, radians as R
F, FT = [(150,38,14),(222,84,20),(255,138,36),(255,196,84)], [(196,60,16),(246,116,26),(255,176,62),(255,226,130)]
B_ = [(206,168,176),(246,232,232),(255,255,252)]
N = [(38,18,44),(74,38,72),(122,72,112)]
m = Modele('''
corps = B(0,0.10,0.37,0.36,0.52,0.36) | smooth_add(B(0,-0.10,0.41,0.38,0.32,0.40), 0.07, voxel_size=0.018) | smooth_add(B(0,-0.17,0.56,0.27,0.24,0.28), 0.06, voxel_size=0.018) | decimate(faces=900) | smooth(80)
tete = B(0,-0.30,0.70,0.42,0.36,0.34) | smooth_add(B(0,-0.40,0.645,0.40,0.22,0.19), 0.07, voxel_size=0.014) | smooth_add(T([(0,-0.42,0.66),(0,-0.53,0.645),(0,-0.62,0.632)], 0.1, [1,0.72,0.42]), 0.05, voxel_size=0.014) | decimate(faces=1300) | smooth(80)
museau = T([(0,-0.44,0.612),(0,-0.53,0.606),(0,-0.606,0.606)], 0.088, [1,0.74,0.46]) | smooth(80)
truffe = BR(0,-0.632,0.655,0.085,0.062,0.056,-15,0,0,16) | smooth(80)
queue = T([(0,0.30,0.42),(0.02,0.46,0.42),(0.06,0.60,0.52),(0.08,0.64,0.68)], 0.1, [0.5,0.9,1.25,0.9]) | smooth(80)
''' + ''.join(f'''
{n} = T([({s*.7*x:.3f},{y+dy},0.36),({s*x:.3f},{y+dy*.4},0.2),({s*x:.3f},{y},0.08)], {r}, [1.1,0.92,0.95], 14) | smooth_add(B({s*x:.3f},{y-.035},0.062,0.17,0.21,0.125), 0.03, voxel_size=0.014) | decimate(faces=380) | smooth(80)
''' for n,s,x,y,dy,r in (('legFL',1,.135,-.15,.02,.078),('legFR',-1,.135,-.15,.02,.078),('legBL',1,.15,.27,-.04,.088),('legBR',-1,.15,.27,-.04,.088))))
m.base('corps','body',F[:3]); m.base('tete','head',F[1:],lo=.5,hi=.95); m.base('museau','head',B_,lo=.5,hi=.66); m.base('truffe','head',N); m.base('queue','tail',F[:3])
for l in ('legFL','legFR','legBL','legBR'):
    m.base(l,l,[N[0],N[1],F[0],F[1],F[2]],lo=0,hi=.42)
    p=m.core[l][0]; s=1 if l[-1]=='L' else -1; yy=-.15 if l[3]=='F' else .27; x=s*(.135 if l[3]=='F' else .15)
    for dx in(-.052,0,.052): # doigts et griffes
        m.meche(l,(x+dx,yy-.1,.062),(dx*2,-1,-.35),(0,0,1),.1,.075,.085,[N[1],N[2]],-.1)
        m.meche(l,(x+dx*1.15,yy-.135,.045),(dx*2,-1,-.38),(0,0,1),.085,.036,.05,[(214,190,205),(255,250,245)],-.25,forme='fine')
    # manchettes de poils
    for k in range(7):
        a=2*pi*k/7+.3; d=V(cos(a),sin(a),0); m.meche(l,V(x,yy,.225)+d*.055,d*.35+V(0,0,-1),d,.115,.085,.05,[F[1],F[2],F[3]] if 0 else F[:3],.12)
# dos et flancs : rangs qui partent vers l'arrière
for r,(y,L) in enumerate(((.36,.15),(.26,.17),(.15,.18),(.04,.18),(-.06,.17))):
    A=[R(a+(9 if r%2 else 0)) for a in range(-105,106,19)]
    m.rang('body','corps',(0,y,.39),A,lambda a:(sin(a),0,cos(a)),lambda a:(sin(a)*.22,1,-.22+.1*cos(a)),L,.12,.05,FT if r%2 else F,.16)
# plastron blanc en trois rangs
for r,(z,L,w) in enumerate(((.27,.13,.09),(.35,.15,.1),(.44,.17,.11),(.53,.17,.105))):
    m.rang('body','corps',(0,-.1,z),[R(a+(8 if r%2 else 0)) for a in range(-64,65,16)],lambda a:(sin(a),-cos(a),0),lambda a:(sin(a)*.35,-.28*cos(a),-1),L,w,.05,B_,.12)
# crinière : trois rangs couchés vers l'arrière, du sommet du crâne aux épaules
for r,(y,z,L,sp) in enumerate(((-.12,.6,.22,140),(-.2,.68,.24,150),(-.27,.69,.22,150))):
    m.rang('head' if r else 'body','tete' if r else 'corps',(0,y,z),[R(a) for a in range(-sp,sp+1,20 if r else 24)],lambda a:(sin(a),.25 if r else 0,cos(a)),lambda a:(sin(a)*.5,1,cos(a)*.35-.3),L,.135,.05,[F,FT,F][r],.2,**({'dos':True} if r==2 else {}))
# joues : éventail blanc puis roux
for s in(1,-1):
    for r,(col,L,off) in enumerate(((F[1:],.21,.03),(B_,.18,0))):
        for k in range(6):
            a=R(28-k*24); h=m.out('tete',(0,-.33,.665),(s*cos(a),-.42+.18*r*-1,sin(a)*.8)); 
            if h: m.meche('head',h[0]-h[1]*.012,(s*cos(a),.42,sin(a)-.12),h[1]+V(0,-.5,0),L*(1-.05*abs(k-2)),.1,.045,col,.08,dos=True)
    # oreilles : grande lame, intérieur sombre, touffes
    m.meche('head',(s*.11,-.27,.80),(s*.36,.06,1),(s*.25,-1,.1),.36,.24,.1,[F[1],F[2],F[1],N[1],N[0]],-.1,cote=.12*s,dos=True)
    m.meche('head',(s*.118,-.318,.83),(s*.36,.06,1),(s*.25,-1,.1),.25,.13,.03,[(120,30,60),(214,84,92),(255,170,140)],-.08,cote=-.12*s*-1)
    for k in range(2): m.meche('head',(s*(.09+.035*k),-.33,.815-.012*k),(s*(.2+.25*k),-.12,1),(0,-1,.2),.13-.02*k,.06,.03,B_,.08,forme='fine')
    # yeux : orbite sombre, iris lumineux, pupille ; sourcil massif
    c=V(s*.112,-1,.725); p,n=m.hit('tete',c,(0,1,0)); d=V(s*.92,.42,.4); 
    st=p-unit(d-n*(d@n))*.075
    m.meche('head',st-n*.006,d,n,.17,.1,.04,[(30,8,40),(40,10,50)],0,cote=.1*s)
    m.meche('head',st+unit(d)*.028+n*.006,d,n,.118,.058,.036,[(255,240,120),(255,214,40),(255,150,10)],0,glow=1,cote=.1*s)
    m.meche('head',st+unit(d)*.052+n*.016,d,n,.045,.026,.02,[(255,255,255),(255,255,240)],0,glow=1)
    q,nb=m.hit('tete',(s*.055,-1,.752),(0,1,0)); m.meche('head',q-nb*.004,(s*.95,.35,.62),nb+V(0,0,.3),.2,.062,.07,F[:3],.05,cote=.06*s,dos=True)
# houppe
for k,(x,L,t) in enumerate(((0,.22,0),(.05,.18,.3),(-.05,.18,-.3),(.025,.15,.12),(-.025,.15,-.12))):
    h=m.out('tete',(x,-.34,.70),(x*2,-.35+.1*(k>2),1)); m.meche('head',h[0]-h[1]*.02,(t,.75,.62-.1*(k>2)),h[1]+V(0,-.3,0),L,.1,.06,FT,.28,dos=True)
# queue en flamme
cu=lambda t: (1-t)**3*V(0,.32,.42)+3*(1-t)**2*t*V(.02,.52,.38)+3*(1-t)*t*t*V(.09,.68,.5)+t**3*V(.08,.66,.78)
for r in range(8):
    t=r/7*.98; c=cu(t); T_=unit(cu(t+.02)-cu(t-.02)); u=unit(np.cross(T_,V(1,0,0))); v=np.cross(T_,u); rad=.05+.075*sin(pi*min(1,t*.8+.12)); w=t>.62
    for k in range(9 if r<7 else 6):
        a=2*pi*(k+.5*(r%2))/(9 if r<7 else 6); d=u*cos(a)+v*sin(a)
        m.meche('tail',c+d*rad,T_*1+d*(.42-.2*t),d,.2+.07*t,.14,.055,B_ if w else [F,FT][r%2],-.12)
m.meche('tail',cu(.97),cu(1)-cu(.95),(0,-1,0),.3,.14,.12,B_,.1)
print('renard',m.tris(),'triangles'); m.json('renard.json')
