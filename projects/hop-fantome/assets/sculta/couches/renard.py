#os body 0 0.1 0.38
#os head 0 -0.2 0.6
#os tail 0 0.32 0.4
#os legFL 0.12 -0.14 0.33
#os legFR -0.12 -0.14 0.33
#os legBL 0.13 0.24 0.33
#os legBR -0.13 0.24 0.33
from forge import *
from math import sin, cos, pi, radians as R
O0,O1,O2=(196,62,18),(245,118,30),(255,160,62); BL,BO=(255,250,244),(238,214,214); N0,N1=(44,22,48),(86,48,84)
m=Modele('''
corps = B(0,0.10,0.375,0.35,0.52,0.35) | smooth_add(B(0,-0.10,0.41,0.37,0.32,0.40), 0.09, voxel_size=0.014) | smooth_add(T([(0,-0.12,0.46),(0,-0.18,0.56),(0,-0.22,0.64)], 0.135, [1,0.95,0.9]), 0.08, voxel_size=0.014) | decimate(faces=900) | smooth(89)
tete = B(0,-0.29,0.715,0.44,0.37,0.36) | smooth_add(B(0,-0.37,0.65,0.43,0.24,0.2), 0.08, voxel_size=0.012) | smooth_add(T([(0,-0.42,0.665),(0,-0.53,0.648),(0,-0.615,0.636)], 0.1, [1,0.72,0.46]), 0.06, voxel_size=0.012) | decimate(faces=1200) | smooth(89)
truffe = B(0,-0.65,0.665,0.09,0.062,0.062,12) | smooth(89)

queue = T([(0,0.28,0.40),(0,0.38,0.385),(0.01,0.48,0.40),(0.03,0.58,0.46),(0.055,0.65,0.56),(0.07,0.67,0.67),(0.07,0.655,0.79),(0.05,0.6,0.9)], 0.13, [0.42,0.56,0.8,1.02,1.12,1.0,0.7,0.2], 14) | smooth(89)
'''+''.join(f'''
{n} = T([({s*.75*x:.3f},{y+dy},0.38),({s*x:.3f},{y+dy*.4},0.2),({s*x:.3f},{y},0.07)], {r}, [1.15,0.9,0.95], 18) | smooth_add(B({s*x:.3f},{y-.04},0.06,0.165,0.21,0.12), 0.035, voxel_size=0.012) | decimate(faces=330) | smooth(89)
''' for n,s,x,y,dy,r in (('legFL',1,.13,-.15,.02,.074),('legFR',-1,.13,-.15,.02,.074),('legBL',1,.145,.27,-.04,.09),('legBR',-1,.145,.27,-.04,.09)))
+''.join(f'''
or{n} = T([({s*.115},-0.25,0.80),({s*.165},-0.245,0.93),({s*.215},-0.235,1.07)], 0.1, [1.0,0.78,0.1], 12) | move(0,0.245,0) | scale(1,0.5,1) | move(0,-0.245,0) | smooth(89)
in{n} = T([({s*.122},-0.292,0.845),({s*.165},-0.282,0.93),({s*.2},-0.258,1.015)], 0.056, [1.0,0.8,0.12], 10) | move(0,0.28,0) | scale(1,0.4,1) | move(0,-0.28,0) | smooth(89)
''' for n,s in(('L',1),('R',-1))))
orange=lambda p,n: mix(mix(O0,O1,sm(p[:,2],.2,.48)),O2,sm(n[:,2],.35,1)*.75)
m.peint('corps','body',orange)
def tete(p,n):
    c=mix(mix(O0,O1,sm(p[:,2],.52,.7)),O2,sm(n[:,2],.3,1)*.8)
    b=np.maximum(sm(-p[:,2]-.10*np.abs(p[:,0])*-1,-.655,-.625), 0)            # bas du visage
    return mix(c,BL,b)
m.peint('tete','head',tete); m.base('truffe','head',[N0,N1])
m.peint('queue','tail',lambda p,n:mix(orange(p,n)*0+np.array(O1),BL,sm(p[:,2],.6,.66)))
for l in('legFL','legFR','legBL','legBR'):
    m.peint(l,l,lambda p,n:mix(mix(N0,N1,sm(n[:,2],.2,1)),orange(p,n),sm(p[:,2],.15,.23)))
for l,x,y in(('legFL',.13,-.15),('legFR',-.13,-.15),('legBL',.145,.27),('legBR',-.145,.27)):
    for dx in(-.05,0,.05):
        m.meche(l,(x+dx,y-.075,.068),(dx*1.6,-1,-.42),(0,0,1),.105,.078,.08,[N0,N1,N1],-.12,forme='douce')
        m.meche(l,(x+dx*1.12,y-.148,.03),(dx*1.6,-1,-.3),(0,0,1),.05,.03,.034,[(220,200,214),(255,252,248)],-.2,forme='douce')
for s,k in((1,'L'),(-1,'R')):
    m.peint('or'+k,'head',lambda p,n:mix(orange(p,n)*0+np.array(O1),N0,sm(p[:,2],.93,1.02))); m.base('in'+k,'head',[(255,176,150),(214,92,104)])
    # joues : collerette rousse dessous, blanche dessus, couchée vers l'arrière
    for col,off,L0,A in(([O1,O2,(255,200,112)],.035,.185,(22,-8,-38,-64)),([BO,BL,BL],0,.165,(12,-18,-46))):
        for j,a in enumerate(A):
            a=R(a); h=m.out('tete',(0,-.30+off,.675),(s*cos(a),-.2,sin(a)*.8)); m.meche('head',h[0]-h[1]*.022-V(0,.02,0),(s*cos(a)*.9,.62,sin(a)*.95-.12),h[1]+V(0,-.45,0),L0*(1-.06*abs(j-1.5)),.14,.06,col,.0,dos=True)
    # œil : orbite, iris lumineux, éclat ; arcade sculptée au-dessus
    p,n=m.hit('tete',(s*.112,-1,.735),(0,1,0)); d=V(s*.92,.42,.36); st=p-unit(d-n*(d@n))*.075
    m.meche('head',st-n*.004,d,n,.168,.098,.03,[N0,N0],0,'douce',.08*s)
    m.meche('head',st+unit(d)*.026+n*.006,d,n,.118,.06,.028,[(255,240,120),(255,210,40),(255,150,20)],0,'large',.08*s,glow=1)
    m.meche('head',st+unit(d)*.046+n*.0165,d,n,.05,.028,.014,[(255,255,255),(255,255,235)],0,'douce',glow=1)
    q,nb=m.hit('tete',(s*.05,-1,.757),(0,1,0)); m.meche('head',q-nb*.012,(s*.93,.36,.5),nb+V(0,-.1,.35),.2,.06,.07,[O0,O1,O2],.02,'douce',.08*s,dos=True)
# houppe : cinq mèches qui coulent vers l'arrière
for x,y,L in((.05,-.33,.2),(-.05,-.33,.2),(0,-.37,.26)):
    h=m.out('tete',(x,y,.72),(x*1.2,-.12,1)); m.meche('head',h[0]-h[1]*.022,(x*2,1,.42),h[1],L,.12,.075,[O1,O2,(255,206,124)],.12,'douce',dos=True)
# poitrail : trois rangs bien à plat
for r,(z,L,sp) in enumerate(((.32,.15,40),(.41,.16,46),(.5,.16,50))):
    m.rang('body','corps',(0,-.12,z),[R(a) for a in np.arange(-sp,sp+1,sp/(2.5 if r%2 else 2))],lambda a:(sin(a),-cos(a),0),lambda a:(sin(a)*.12,-.12,-1),L,.115,.05,[BO,BL,BL],.0,enf=.012,var=.04)
# queue : rangs couchés, blanc au bout
C_=[V(0,.38,.385),V(.01,.48,.40),V(.03,.58,.46),V(.055,.65,.56),V(.07,.67,.67),V(.07,.655,.79)]; Q=[.073,.104,.133,.146,.13,.091]
for r in range(6):
    T_=unit(C_[min(r+1,5)]-C_[max(r-1,0)]) if r<5 else V(-.1,-.35,1); T_=unit(T_); u=unit(np.cross(T_,V(1,0,0))); v=np.cross(T_,u); nn=(6,7,8,8,7,5)[r]
    for k in range(nn):
        a=2*pi*(k+.5*(r%2))/nn; d=u*cos(a)+v*sin(a); m.meche('tail',C_[r]+d*(Q[r]-.02),T_+d*.16*(r<4),d,(.16,.17,.18,.19,.2,.2)[r],.15 if r<5 else .11,.05,[BO,BL,BL] if r>3 else [O0 if r<2 else O1,O2,(255,190,96)],-.05,dos=r>3)
print('renard',m.tris(),'triangles',{l:sum(len(x[3]) for x in m.parts if x[0]==l) for l in {x[0] for x in m.parts}}); m.json('renard.json')
