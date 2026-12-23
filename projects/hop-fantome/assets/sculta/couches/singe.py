#os body 0 0 0.36
#os head 0 0 0.56
#os tail 0 0.12 0.26
#os armL 0.18 -0.01 0.47
#os armR -0.18 -0.01 0.47
#os legFL 0.1 0 0.24
#os legFR -0.1 0 0.24
from outils_faune import *
D,B,C=(66,24,26),(142,66,30),(206,112,48); G0,G1,G2=(236,120,16),(255,186,38),(255,222,104); P0,P1,P2=(196,120,86),(240,184,134),(255,220,176); K0,K1=(44,20,34),(86,46,58)
m=Modele('''
corps = B(0,0.01,0.44,0.38,0.29,0.27) | smooth_add(B(0,0.03,0.28,0.27,0.25,0.24), 0.10, voxel_size=0.014) | smooth_add(B(0.13,0.0,0.485,0.21,0.22,0.20), 0.05, voxel_size=0.014) | smooth_add(B(-0.13,0.0,0.485,0.21,0.22,0.20), 0.05, voxel_size=0.014) | smooth_add(T([(0,0.0,0.52),(0,-0.04,0.62)], 0.09, [1,0.9]), 0.05, voxel_size=0.014) | decimate(faces=1250) | smooth(89)
tete = B(0,-0.05,0.755,0.37,0.34,0.33) | smooth_add(B(0,-0.17,0.69,0.25,0.18,0.17), 0.05, voxel_size=0.012) | smooth_add(B(0.105,-0.035,0.685,0.20,0.21,0.18), 0.05, voxel_size=0.012) | smooth_add(B(-0.105,-0.035,0.685,0.20,0.21,0.18), 0.05, voxel_size=0.012) | smooth_add(B(0,-0.17,0.80,0.27,0.12,0.09), 0.05, voxel_size=0.012) | decimate(faces=1560) | smooth(89)
'''+''.join(f'''
arm{n} = T([({s*.14},0.0,0.485),({s*.235},0.025,0.385),({s*.275},0.01,0.30),({s*.285},-0.07,0.20),({s*.28},-0.11,0.14)], 0.071, [1.15,0.92,1.0,1.08,0.8], 16) | smooth_add(B({s*.278},-0.13,0.10,0.125,0.135,0.105), 0.03, voxel_size=0.011) | decimate(faces=560) | smooth(89)
legF{n} = B({s*.115},-0.01,0.225,0.155,0.20,0.17) | smooth_add(T([({s*.13},-0.03,0.19),({s*.137},0.0,0.13),({s*.137},0.015,0.06)], 0.056, [1.1,0.95,0.9], 16), 0.04, voxel_size=0.011) | smooth_add(B({s*.14},-0.045,0.042,0.125,0.21,0.08), 0.03, voxel_size=0.011) | decimate(faces=420) | smooth(89)
''' for n,s in(('L',1),('R',-1))))
poil=lambda p,n:mix(mix(D,B,sm(p[:,2],.14,.44)),C,sm(n[:,2]+n[:,1]*.2,.3,1)*.85)
decoupe(m,'corps',lambda p:np.where(p[:,1]<.02,1-(p[:,0]/np.interp(p[:,2],[.2,.45],[.085,.135]))**2-np.abs((p[:,2]-.365)/.165)**2.6,-1.),'plastron','dos')
m.peint('dos','body',poil); m.peint('plastron','body',lambda p,n:mix(P0,P2,sm(p[:,2],.2,.48)))
# masque du visage : deux lobes au-dessus des yeux, museau
def masque(p):
    x,z=abs(p[:,0]),p[:,2]; a=1-((x-.062)/.082)**2-((z-.775)/.088)**2; b=1-(x/.125)**2-((z-.688)/.082)**2
    return np.where(p[:,1]<-.05,np.maximum(a,b),-1.)
decoupe(m,'tete',masque,'face','poil')
decoupe(m,'poil',lambda p:.745+.35*(p[:,1]+.05)*-1+.25*abs(p[:,0])-.03-p[:,2],'favoris','poil')
m.peint('favoris','head',lambda p,n:mix(G0,G1,sm(p[:,2],.60,.74)))
m.peint('poil','head',lambda p,n:mix(mix(D,B,sm(p[:,2],.6,.76)),C,sm(n[:,2],.3,1)*.8))
m.peint('face','head',lambda p,n:mix(mix(P0,P1,sm(p[:,2],.61,.69)),P2,sm(-n[:,1]*.7+n[:,2]*.6,.35,1)*.9))
for s in(1,-1):
    oeil(m,'tete',s,.082,.772,.1,.05,[(250,255,220),(110,255,170),(0,190,130)],K0,.42)
    arcade(m,'tete',[(s*.014,.782),(s*.06,.812),(s*.115,.845)],[.016,.026,.009],[B,C,C])
    # narines, bouche
    q,n=m.hit('tete',(s*.022,-1,.715),(0,1,0)); plaque(m,'head','tete',q,n,(s,0,.5),disque(.013,.008,8),.004,[K0,K0],0,ann=(1,))
    P=[]
    for x,z in((0,.66),(.035,.657),(.072,.645)): h=m.hit('tete',(s*x,-1,z),(0,1,0)); P.append(h[0])
    tube(m,'head',P,[.006,.0065,.002],[K1,K1],(0,0,1),.8,6,2)
    # oreilles : pavillon et creux
    k=V(s*.195,-.02,.765); tube(m,'head',[k+V(-s*.05,.0,0),k+V(-s*.01,0,.0),k+V(s*.028,.012,.002),k+V(s*.04,.02,.004)],[.03,.055,.058,.03],[P0,P1,P1],(0,.35,1),.8,12,2)
    # joues dorées : deux éventails de mèches couchées vers l'arrière
    for col,y,L0,A,d in(([G0,G0,G1],.045,.16,(-20,5),.8),([G0,G1,G2],-.02,.175,(-58,-32,-7),.55)):
        for j,a in enumerate(A):
            a=R(a); h=m.out('tete',(0,y,.70),(s*cos(a),-.05,sin(a))); m.meche('head',h[0]-h[1]*.03,(s*cos(a),d,sin(a)*.8-.12),h[1]+V(0,-.35,0),L0,.14,.065,col,.0,dos=True)
# crête : grandes mèches d'or qui coulent vers l'arrière, de plus en plus couchées
for x,y,L,W,z in((0,.13,.17,.13,.0),(.055,.075,.19,.13,.22),(-.055,.075,.19,.13,.22),(0,.04,.21,.13,.36),(.05,-.05,.23,.13,.5),(-.05,-.05,.23,.13,.5),(0,-.12,.27,.135,.58)):
    h=m.out('tete',(0,-.05,.76),(x,y+.05,.17)); m.meche('head',h[0]-h[1]*.026,(x*2.6,.95,z),h[1],L,W,.08,[G0,G1,G2],.14,'douce',dos=True)
for n,s in(('L',1),('R',-1)):
    a='arm'+n; l='legF'+n
    m.peint(a,a,lambda p,q:mix(mix(K0,G0,sm(p[:,2],.14,.21)),mix(G1,poil(p,q),sm(p[:,2],.23,.37)),sm(p[:,2],.17,.25)))
    m.peint(l,l,lambda p,q:mix(mix(K0,K1,sm(q[:,2],.2,1)),poil(p,q)*1.05,sm(p[:,2],.08,.15)))
    for j,dx in enumerate((-.04,-.014,.014,.04)):
        x=s*.278+dx; y=-.165-.008*(j in(1,2))
        tube(m,a,[(x*1.0,y+.03,.115),(x+dx*.15,y-.02,.105),(x+dx*.1,y-.035,.065),(x,y-.01,.035)],[.016,.0175,.0165,.011],[K0,K1,K1],seg=7,k=1)
    tube(m,a,[(s*.235,-.12,.11),(s*.208,-.155,.095),(s*.205,-.18,.065)],[.018,.018,.011],[K0,K1,K1],seg=7,k=1)
    for j,dx in enumerate((-.045,-.015,.015,.045)):
        x=s*.14+dx; tube(m,l,[(x,-.12,.045),(x+dx*.2,-.165,.04),(x+dx*.3,-.195,.02)],[.017,.019,.012],[K0,K1,K1],seg=7,k=1)
# queue : longue courbe, spirale au bout
Q=[(0,.08,.27),(.01,.17,.235),(.03,.29,.22),(.05,.40,.28),(.06,.455,.40),(.06,.44,.53)]
c,r0=V(.06,.35,.56),.09
for j,a in enumerate(np.arange(20,400,45)): r=r0*(1-j*.075); Q.append(c+V(.004*j,cos(R(a))*r,sin(R(a))*r))
nq=len(Q); tube(m,'tail',Q,np.interp(np.arange(nq),[0,2,5,nq-3,nq-1],[.044,.036,.036,.034,.014]),[B,B,C,C,G0,G1,G2],(1,0,0),1,8,2)
fin(m,'singe')
