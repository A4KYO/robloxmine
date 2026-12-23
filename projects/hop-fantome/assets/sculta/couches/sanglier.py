#os body 0 0.05 0.5
#os head 0 -0.24 0.58
#os tail 0 0.52 0.58
#os legFL 0.185 -0.15 0.34
#os legFR -0.185 -0.15 0.34
#os legBL 0.17 0.36 0.34
#os legBR -0.17 0.36 0.34
from pelage import *
G0,G1,G2=(84,42,36),(168,88,52),(226,148,88); M0,M1,M2=(34,20,34),(66,40,50),(112,70,70); I0,I1,I2=(214,170,110),(255,238,200),(255,254,244); P0,P1=(128,66,70),(206,126,116); S0,S1=(28,20,34),(74,54,66)
m=Modele('''
corps = B(0,0.22,0.50,0.46,0.62,0.45) | smooth_add(B(0,-0.08,0.57,0.52,0.50,0.58), 0.12, voxel_size=0.016) | smooth_add(B(0,-0.05,0.78,0.24,0.42,0.22), 0.12, voxel_size=0.016) | smooth_add(B(0,-0.26,0.56,0.38,0.30,0.42), 0.10, voxel_size=0.016) | decimate(faces=1300) | smooth(89)
tete = B(0,-0.39,0.60,0.41,0.42,0.40) | smooth_add(B(0,-0.45,0.515,0.42,0.28,0.24), 0.07, voxel_size=0.012) | smooth_add(T([(0,-0.50,0.57),(0,-0.63,0.52),(0,-0.745,0.485)], 0.135, [1.1,0.86,0.72]), 0.07, voxel_size=0.012) | decimate(faces=1800) | smooth(89)
groin = loft([(0,circle2d(0.09,segs=20)),(0.05,circle2d(0.098,segs=20)),(0.066,circle2d(0.09,segs=20)),(0.074,circle2d(0.074,segs=20))]) | scale(1.08,0.9,1) | rot(84,0,0) | move(0,-0.80,0.482) | smooth(50)
'''+''.join(f'''
legF{k} = BR({s*.185},-0.13,0.42,0.22,0.32,0.42,6,0,0) | smooth_add(T([({s*.185},-0.14,0.32),({s*.185},-0.135,0.2),({s*.185},-0.15,0.08)], 0.082, [1.15,0.86,0.9], 14), 0.05, voxel_size=0.013) | decimate(faces=480) | smooth(89)
legB{k} = BR({s*.175},0.35,0.38,0.21,0.35,0.40,-12,0,0) | smooth_add(T([({s*.175},0.37,0.30),({s*.175},0.425,0.20),({s*.175},0.375,0.08)], 0.078, [1.2,0.86,0.9], 14), 0.05, voxel_size=0.013) | decimate(faces=520) | smooth(89)
''' for k,s in(('L',1),('R',-1))))
def poil(p,n):
    c=mix(mix(G0,G1,sm(p[:,2],.16,.52)),G2,sm(n[:,2],.35,1)*.55); return mix(c,G2,sm(-n[:,2],.4,.9)*sm(p[:,2],.2,.3)*.35)
def corps(p,n): return mix(poil(p,n),M1,sm(p[:,2]-1.3*np.abs(p[:,0])+.25*np.minimum(p[:,1],0)-.18*np.maximum(p[:,1],0),.56,.74)*.85)
m.peint('corps','body',corps)
def tete(p,n):
    c=mix(mix(G0,G1,sm(p[:,2],.42,.62)),G2,sm(n[:,2],.35,1)*.6)
    c=mix(c,(236,186,140),sm(-p[:,1]*.3-p[:,2]+.2*np.abs(p[:,0]),-.36,-.28)*sm(p[:,2],.36,.44))
    return mix(c,M1,sm(-p[:,1],.71,.79)*.8)
m.peint('tete','head',tete)
m.peint('groin','head',lambda p,n:mix(P0,P1,sm(-n[:,1],.3,.95)))
def sabot(l,x,y,e=1.0):
    for dx in(-.044,.044):
        a=[(-.046,.06,0),(-.046,-.055,0),(0,-.10,0),(.046,-.055,0),(.046,.06,0),(0,.078,0)]; P=[];n=6
        for z,k in((.0,1.0),(.05,.94),(.085,.86),(.118,.60)): P+=[(x+dx+q[0]*k,y+q[1]*k+(.012*z/.1),z) for q in a]
        P=V(*P); g=P.mean(0); I=[]
        for r in range(3):
            for j in range(n): A,B_,C,D=r*n+j,r*n+(j+1)%n,(r+1)*n+j,(r+1)*n+(j+1)%n; I+=[(A,B_,D),(A,D,C)]
        for j in range(1,n-1): I+=[(0,j+1,j),(3*n,3*n+j,3*n+j+1)]
        I=np.array(I); f=np.cross(P[I[:,1]]-P[I[:,0]],P[I[:,2]]-P[I[:,0]]); bad=((P[I].mean(1)-g)*f).sum(1)<0; I[bad]=I[bad][:,::-1]
        Q=P[I].reshape(-1,3); f=unit(np.cross(P[I[:,1]]-P[I[:,0]],P[I[:,2]]-P[I[:,0]])); nn=np.repeat(f,3,0); vn=normales(P,I)[I].reshape(-1,3); nn=np.where((nn*vn).sum(1)[:,None]>.72,vn,nn)
        m.add(l,Q,unit(nn),np.arange(len(Q)).reshape(-1,3),mix(S0,S1,sm(Q[:,2],.0,.11)))
for l,x,y in(('legFL',.185,-.165),('legFR',-.185,-.165),('legBL',.175,.36),('legBR',-.175,.36)):
    m.peint(l,l,lambda p,n:mix(mix(M0,M1,sm(n[:,2],-.3,1)),poil(p,n),sm(p[:,2],.12,.32))); sabot(l,x,y)
# crinière : crête centrale couchée vers l'arrière, encadrée de deux rangs plats
C_=(0,.10,.45)
for y,L in((.20,.26),(.06,.28),(-.08,.28),(-.20,.26)):
    for s in(1,-1): coulee(m,'body','corps',(0,y+.05,.5),(s*.085,y,.9),(s*.35,1,-.1),L*.9,.07,.035,[M0,M1,M2],leve=.03,enf=.3,ouvert=False)
    coulee(m,'body','corps',(0,y+.05,.5),(0,y,.95),(0,1,0),L,.062,.055,[M0,M1,M2],leve=.075,enf=.45)
for k,s in(('L',1),('R',-1)):
    # défenses d'ivoire, grandes puis petites
    lame(m,'head',courbe([(s*.085,-.665,.455),(s*.165,-.72,.435),(s*.225,-.775,.475),(s*.255,-.81,.55),(s*.245,-.815,.63)],11),(s*.6,-1,.2),.045,.043,[I0,I1,I2,I2],'corne',8)
    lame(m,'head',courbe([(s*.08,-.60,.44),(s*.165,-.625,.45),(s*.205,-.645,.505),(s*.205,-.65,.56)],7),(s*.6,-1,.2),.028,.027,[I0,I1,I2],'corne',7)
    oeil(m,'tete',s,.108,.635,.125,.062,.46,[(255,236,150),(255,140,30),(230,40,10)],((26,14,26),(26,14,26)))
    arcade(m,'tete',[(s*.03,.645),(s*.09,.675),(s*.15,.73),(s*.18,.785)],.042,.044,[M0,M1,M2])
    n=m.hit('groin',(s*.034,-2,.485),(0,1,0)); lame(m,'head',[n[0]+V(0,-.001,z) for z in np.linspace(-.027,.027,8)],n[1],.017,.005,[(60,26,40)]*2,'boule',8)
    oreille(m,'head',[(s*.115,-.335,.69),(s*.20,-.315,.83),(s*.265,-.28,.91),(s*.31,-.215,.96)],(s*.3,-1,.15),lambda t:np.interp(t,[0,.12,.38,.65,.85,.95,1],[.62,.86,1,.76,.4,.17,0])*.075,.5,.3,lambda p,n:mix(mix(G1,G2,sm(n[:,2],0,1)*.6),M1,sm(p[:,2],.84,.94)),lambda t,u:mix(P0,P1,sm(abs(u),.1,1)),10)
# toupet entre les oreilles
for x,L in((.05,.22),(-.05,.22),(0,.28)): coulee(m,'head','tete',(0,-.37,.60),(x,-.44,.85),(x*2,1,0),L,.052,.04,[M0,M1,M2],leve=.05,enf=.35)
# queue à toupet
Q=courbe([(0,.46,.60),(0,.55,.60),(.01,.60,.53),(.02,.61,.44)],8); lame(m,'tail',Q,(0,1,.5),.034,.034,[G1,G1,G0],'corne',7)
for dx in(-.02,.02): lame(m,'tail',courbe([(.012+dx*.3,.598,.51),(.015+dx,.625,.44),(.02+dx*1.2,.635,.37),(.02+dx*.4,.645,.31)],7),(dx*8,1,.2),.036,.034,[M0,M1,M2])
fin(m,'sanglier')
