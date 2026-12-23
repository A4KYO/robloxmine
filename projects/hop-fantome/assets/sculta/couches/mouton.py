#os body 0 0.08 0.5
#os head 0 -0.32 0.66
#os legFL 0.15 -0.17 0.36
#os legFR -0.15 -0.17 0.36
#os legBL 0.16 0.29 0.36
#os legBR -0.16 0.29 0.36
from pelage import *
L0,L1,L2=(176,156,190),(240,228,226),(255,252,240); N0,N1,N2=(40,28,54),(78,58,90),(124,100,136); K0,K1,K2=(112,66,44),(204,150,88),(250,220,160); S0,S1=(30,22,40),(70,54,80)
m=Modele('''
corps = B(0,0.13,0.52,0.50,0.66,0.46) | smooth_add(B(0,-0.13,0.56,0.45,0.38,0.46), 0.10, voxel_size=0.015) | smooth_add(T([(0,-0.14,0.60),(0,-0.24,0.67),(0,-0.31,0.73)], 0.15, [1.2,1.05,0.95]), 0.08, voxel_size=0.015) | decimate(faces=500) | smooth(89)
tete = B(0,-0.40,0.81,0.35,0.34,0.34) | smooth_add(T([(0,-0.44,0.79),(0,-0.56,0.735),(0,-0.67,0.685)], 0.125, [1.12,0.92,0.76]), 0.07, voxel_size=0.011) | smooth_add(B(0,-0.69,0.695,0.155,0.10,0.10), 0.03, voxel_size=0.011) | decimate(faces=1020) | smooth(89)
'''+''.join(f'''
legF{k} = BR({s*.155},-0.16,0.36,0.17,0.21,0.28,0,0,0) | smooth_add(T([({s*.155},-0.16,0.32),({s*.155},-0.165,0.2),({s*.155},-0.17,0.09)], 0.066, [1.1,0.86,0.92], 14), 0.04, voxel_size=0.012) | decimate(faces=300) | smooth(89)
legB{k} = BR({s*.165},0.29,0.37,0.19,0.29,0.32,-10,0,0) | smooth_add(T([({s*.165},0.30,0.30),({s*.165},0.345,0.20),({s*.165},0.31,0.09)], 0.068, [1.15,0.86,0.92], 14), 0.04, voxel_size=0.012) | decimate(faces=330) | smooth(89)
''' for k,s in(('L',1),('R',-1))))
laine=lambda p,n:mix(mix(L0,L1,sm(p[:,2],.16,.42)),L2,sm(n[:,2],.1,1)*.8)
m.peint('corps','body',lambda p,n:laine(p,n)*.95)
def tete(p,n):
    c=mix(mix(N0,N1,sm(p[:,2],.64,.82)),N2,sm(n[:,2],.3,1)*.6); return mix(c,N2,sm(-p[:,1],.60,.72)*.35)
m.peint('tete','head',tete)
def sabot(l,x,y):
    # onglons : deux coins arrondis
    for dx in(-.036,.036):
        a=[(-.040,.052,.0),(-.040,-.048,.0),(0,-.088,.0),(.040,-.048,.0),(.040,.052,.0),(0,.068,0)]; P=[];n=6
        for z,k in((.0,1.0),(.05,.93),(.08,.86),(.112,.60)): P+=[(x+dx+q[0]*k,y+q[1]*k+(.012*z/.1),z) for q in a]
        P=V(*P); g=P.mean(0); I=[]
        for r in range(3):
            for j in range(n): A,B_,C,D=r*n+j,r*n+(j+1)%n,(r+1)*n+j,(r+1)*n+(j+1)%n; I+=[(A,B_,D),(A,D,C)]
        for j in range(1,n-1): I+=[(0,j+1,j),(3*n,3*n+j,3*n+j+1)]
        I=np.array(I); f=np.cross(P[I[:,1]]-P[I[:,0]],P[I[:,2]]-P[I[:,0]]); bad=((P[I].mean(1)-g)*f).sum(1)<0; I[bad]=I[bad][:,::-1]
        Q=P[I].reshape(-1,3); f=unit(np.cross(P[I[:,1]]-P[I[:,0]],P[I[:,2]]-P[I[:,0]])); nn=np.repeat(f,3,0); vn=normales(P,I)[I].reshape(-1,3); nn=np.where((nn*vn).sum(1)[:,None]>.72,vn,nn)
        m.add(l,Q,unit(nn),np.arange(len(Q)).reshape(-1,3),mix(S0,S1,sm(Q[:,2],.0,.11)))
for l,x,y in(('legFL',.155,-.18),('legFR',-.155,-.18),('legBL',.165,.30),('legBR',-.165,.30)):
    m.peint(l,l,lambda p,n:mix(mix(N0,N1,sm(n[:,2],-.3,1)),laine(p,n),sm(p[:,2],.17,.30))); sabot(l,x,y)
# toison : larges mèches rondes en tuiles régulières, la rangée du haut recouvre celle du bas
C_=V(0,.08,.54)
for el,n,L in((-26,11,.17),(-2,13,.22),(24,12,.23),(50,9,.23),(74,5,.22)):
    for j in range(n):
        a=2*pi*(j+(.5 if el in(-2,50) else 0))/n; ce,se=cos(R(el)),sin(R(el)); r=V(sin(a)*.27*ce,-cos(a)*.40*ce,se*.27); h=m.out('corps',C_,r)[0]
        if h[1]<-.10 and h[2]>.70: continue # place de la tête et des cornes
        coulee(m,'body','corps',C_,C_+r*1.0,(sin(a)*.5,-cos(a)*.3+.25,-1 if el<70 else -.4),L,.088 if n>9 else .10,.052,[L0,L1,L2] if el<30 else [L1,L2,L2],forme='ronde',enf=.35,leve=.008,k=5,n=7,ouvert=el>-20)
for x,z in((0,.60),(-.055,.52),(.055,.52)): lame(m,'body',courbe([(x*.6,.42,z+.06),(x,.53,z+.03),(x*1.1,.555,z-.08)],6),(0,1,.3),.07,.05,[L0,L1,L2],'ronde')
for s_ in(1,-1):
    for y,z in((-.20,.74),(-.10,.86)): coulee(m,'body','corps',C_,(s_*.2,y,z),(s_*.3,.15,-1),.21,.085,.05,[L1,L2,L2],forme='ronde',enf=.3,leve=0,k=5,n=7,ouvert=True)
# guêtres de laine en haut des pattes
for l,x,y in(('legFL',.155,-.16),('legFR',-.155,-.16),('legBL',.165,.30),('legBR',-.165,.30)):
    for j in range(5): a=2*pi*(j+.5*(y>0))/5; coulee(m,l,l,(x,y,.31),(x+sin(a)*.05,y-cos(a)*.05,.36),(0,0,-1),.16,.078,.036,[L0,L1,L2],forme='ronde',enf=.35,leve=.004,k=5,n=6)
for k,s in(('L',1),('R',-1)):
    # cornes enroulées
    P=[]
    for u in np.linspace(0,1,20):
        a=R(135-268*u); r=.195*(1-.45*u); P.append((s*(.07+.235*u**.85),-.275+r*cos(a),.825+r*sin(a)))
    lame(m,'head',P,(s,0,0),.088,.078,[K2,K1,K1,K0],'corne',8,arete=.14,anneaux=1)
    oeil(m,'tete',s,.085,.80,.125,.066,.42,[(255,252,190),(255,206,50),(255,128,10)],((20,12,30),(20,12,30)))
    arcade(m,'tete',[(s*.026,.815),(s*.075,.84),(s*.125,.885),(s*.145,.93)],.032,.032,[N0,N1,N2])
    # narine
    q=m.hit('tete',(s*.036,-2,.705),(0,1,0)); lame(m,'head',[q[0]+V(s*-.012,0,-.006),q[0]+V(0,-.002,0),q[0]+V(s*.014,.004,.008)],q[1],.010,.006,[S0,S0],'boule',6)
    # oreille tombante derrière la corne
    oreille(m,'head',[(s*.10,-.285,.83),(s*.22,-.29,.845),(s*.32,-.30,.815),(s*.39,-.31,.76)],(0,-1,.35),lambda t:np.interp(t,[0,.15,.45,.75,.92,1],[.5,.8,1,.72,.34,0])*.05,.5,.3,lambda p,n:np.broadcast_to(np.array(N1,float),p.shape),lambda t,u:mix((150,84,110),(196,130,146),sm(abs(u),.1,1)),8)
# toupet de laine et collerette
for x,y,L in((.07,-.44,.17),(-.07,-.44,.17),(0,-.50,.19)): coulee(m,'head','tete',(0,-.40,.78),(x,y,.95),(x*2,1,0),L,.075,.05,[L1,L2,L2],forme='ronde',enf=.4,leve=.01,n=7,ouvert=True)
fin(m,'mouton')
