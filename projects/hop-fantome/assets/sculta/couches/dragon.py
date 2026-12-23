#os body 0 0.1 0.42
#os head 0 -0.24 0.72
#os wingL 0.12 0.06 0.58
#os wingR -0.12 0.06 0.58
#os tail 0 0.34 0.4
#os legFL 0.155 -0.09 0.36
#os legFR -0.155 -0.09 0.36
#os legBL 0.16 0.29 0.36
#os legBR -0.16 0.29 0.36
from aides_volants import *
D0,D1,D2=(54,14,30),(140,22,38),(224,62,48); K0,K1,K2=(20,14,26),(44,32,48),(88,66,84)
L0,L1,L2,L3=(226,70,10),(255,140,20),(255,200,60),(255,244,170); IV=[(120,84,60),(255,206,110),(255,246,206)]
m=Modele('''
corps = B(0,-0.03,0.435,0.40,0.40,0.42,30) | smooth_add(B(0,0.16,0.40,0.33,0.50,0.34), 0.09, voxel_size=0.014) | smooth_add(B(0,0.29,0.40,0.36,0.32,0.34), 0.07, voxel_size=0.014) | smooth_add(T([(0,-0.06,0.50),(0,-0.17,0.62),(0,-0.23,0.73),(0,-0.25,0.80)], 0.125, [1.25,1.05,0.95,0.9]), 0.08, voxel_size=0.014) | decimate(faces=1140) | smooth(89)
tete = B(0,-0.31,0.845,0.33,0.34,0.28,30) | smooth_add(T([(0,-0.40,0.825),(0,-0.52,0.80),(0,-0.645,0.785)], 0.1, [1.1,0.88,0.72], 24) | move(0,0,-0.79) | scale(1.05,1,0.80) | move(0,0,0.80), 0.06, voxel_size=0.012) | smooth_add(B(0.04,-0.665,0.822,0.065,0.09,0.06), 0.025, voxel_size=0.011) | smooth_add(B(-0.04,-0.665,0.822,0.065,0.09,0.06), 0.025, voxel_size=0.011) | smooth_add(B(0.10,-0.33,0.775,0.13,0.22,0.15), 0.04, voxel_size=0.012) | smooth_add(B(-0.10,-0.33,0.775,0.13,0.22,0.15), 0.04, voxel_size=0.012) | decimate(faces=1140) | smooth(89)
machoire = B(0,-0.50,0.700,0.165,0.36,0.085,24) | smooth_add(B(0,-0.36,0.725,0.24,0.20,0.12), 0.04, voxel_size=0.012) | decimate(faces=340) | smooth(89)
'''+''.join(f'''
{n} = T([({s*x*.8:.3f},{y+dy},0.42),({s*x},{y+dy*.6-.01},0.27),({s*x},{y+dz},0.15),({s*x},{y},0.075)], {r}, [1.2,1.05,0.74,0.8], 20) | smooth_add(B({s*x},{y-.045},0.06,0.175,0.235,0.12), 0.035, voxel_size=0.012) | cut(box(1,2,0.2) | move(0,0,-0.1)) | decimate(faces=400) | smooth(80)
''' for n,s,x,y,dy,dz,r in (('legFL',1,.155,-.13,.05,.03,.083),('legFR',-1,.155,-.13,.05,.03,.083),('legBL',1,.165,.27,.02,.05,.10),('legBR',-1,.165,.27,.02,.05,.10))))
peau=lambda p,n: mix(mix(D0,D1,sm(p[:,2],.16,.46)),D2,sm(n[:,2],.25,1)*.75)
m.peint('corps','body',lambda p,n: mix(peau(p,n),D1,sm(p[:,2],.62,.70)))
m.peint('tete','head',lambda p,n: mix(mix(mix(D0,D1,sm(p[:,2],.7,.82)),D2,sm(n[:,2],.2,1)*.8),K1,sm(-p[:,1],.52,.70)*.75))
m.peint('machoire','head',lambda p,n: mix(K1,D0,sm(p[:,1],-.5,-.32)))
# ventre : magma visible entre des dalles d'obsidienne
AX=lambda v: (spline([(0,-.2,.72),(0,-.13,.60),(0,-.04,.46),(0,.06,.40)],41)[int(round(v*40))], R(-6+84*v**1.5))
def dv(u,v):
    c,e=AX(v); a=(u-.5)*2*R(52-10*v); return c,(sin(a),-cos(a)*cos(e),-cos(a)*sin(e))
dalle(m,'body','corps',0,lambda v,u:dv(u,.03+.94*v),12,9,lambda v,u:.004 if 0<u<1 and 0<v<1 else -.012,lambda v,u:ramp([L0,L1,L2,L1,L0],u),glow=1)
ND=6
for k in range(ND):
    v0=.0+k/ND; v1=v0+1/ND
    f=lambda v,u:dv(u,min(1,max(0,v0+(v1-v0)*(.03+.94*np.interp(v,[0,.34,.67,1],[0,.16,.84,1]))+.05*(1-(2*u-1)**2)*1)))
    dalle(m,'body','corps',0,f,4,9,lambda v,u:-.01 if u in(0,1) or v in(0,1) else .024,lambda v,u:mix(mix(K0,K1,sm(v,0,.6)),K2,sm(1-np.abs(2*u-1),.3,1)*.6))
# gueule : lueur de forge, crocs
tube(m,'head',[(0,-.36,.742),(0,-.50,.742),(0,-.635,.748)],[.10,.085,.05],lambda t,a,p,n:ramp([L1,L2,L1],t),12,5,.22,glow=1)
for s in(1,-1):
    for x,y,l in((.052,-.655,.055),(.075,-.56,.035)): tube(m,'head',[(s*x,y,.768),(s*x,y-.004,.768-l*.6),(s*x*.97,y+.006,.768-l)],[.016,.013,.002],[(255,250,232)]*2,6,4,rond=(0,0))
    q,n=m.hit('tete',(s*.042,-2,.826),(0,1,0)); m.meche('head',q-n*.004-V(s*.016,0,.004),(s*1,.25,.35),n,.042,.022,.012,[L1,L2,L1],0,'sobre',glow=1)
    oeil(m,'head','tete',s,.099,.843,.84,[L3,L2,(255,110,10)],[K0,K0],0,arcade=0,d=(.82,.62,.36))
    sourcil(m,'head','tete',s,[(.043,.858),(.075,.875),(.11,.898),(.134,.918)],[.015,.030,.028,.012],[K1,K1,K2,K2],plat=.65)
    # cornes : grande paire vers l'arrière, petite paire à la joue
    corne=lambda t,a,p,n: ramp([K0,K1,K1,L0,L2,L3],t)
    tube(m,'head',[(s*.085,-.27,.93),(s*.125,-.19,1.02),(s*.175,-.07,1.09),(s*.20,.07,1.12),(s*.185,.20,1.18),(s*.15,.27,1.27)],[.058,.054,.045,.034,.02,.003],corne,9,16,rond=(0,0))
    tube(m,'head',[(s*.13,-.27,.80),(s*.185,-.18,.80),(s*.225,-.08,.825),(s*.235,.01,.885)],[.04,.034,.022,.003],corne,7,8,rond=(0,0))
# crête : plaques nettes couchées, bord incandescent
ECU=[(-.52,-.25),(-.42,.30),(-.02,.80),(.62,1.0),(.60,.45),(.50,-.25)]
def crete(os,p,av,h,l,ep=.036):
    p=V(*p); t=unit(V(*av)); x=V(1,0,0); x=unit(x-t*(x@t)); n=np.cross(t,x); n=n*np.sign(n[2]+1e-9)
    plaque(m,os,ECU,(.05,.2),lambda uv,w:p+np.outer(uv[:,0]*l,t)+np.outer(uv[:,1]*h,n)+np.outer(w,x),ep,lambda r,f,uv:mix(mix(K0,K2,sm(uv[:,1],0,.9)),L2,sm(r,.86,1)*sm(uv[:,1],.05,.5)),12,(.78,1))
for y,z,h,l,d in((-.135,.80,.075,.10,(0,.55,-1)),(-.07,.68,.09,.115,(0,.7,-1)),(.02,.60,.10,.125,(0,1,-.6)),(.13,.565,.105,.13,(0,1,-.15)),(.25,.56,.095,.125,(0,1,-.12)),(.36,.535,.08,.11,(0,1,-.45))):
    q,n=m.out('corps',(0,y,z-.12),(0,.5 if z>.62 else 0,1)); crete('body',q-n*.004,d,h,l)
# queue
QP=[(0,.24,.41),(0,.42,.375),(.015,.60,.29),(.06,.78,.21),(.14,.94,.19),(.215,1.06,.255),(.23,1.13,.37)]; QR=[.15,.128,.098,.073,.052,.036,.022]
tube(m,'tail',QP,QR,lambda t,a,p,n:mix(mix(mix(D1,D0,sm(t,.3,1)),D2,sm(n[:,2],.2,1)*.7),K1,sm(-n[:,2],.45,.8)),11,17)
qs=spline(QP,101); qr=spline(np.array(QR)[:,None],101)[:,0]
for u,h in((.24,.07),(.37,.06),(.50,.052),(.62,.044),(.74,.036)):
    i=int(u*100); t=unit(qs[i+2]-qs[i-2]); x=unit(V(1,0,0)-t*t[0]); n=np.cross(t,x); n=n*np.sign(n[2]); crete('tail',qs[i]+n*(qr[i]-.004),t,h,h*1.25,.03)
t=unit(qs[-1]-qs[-6]); x=unit(np.cross(t,V(1,.0,0))); w=np.cross(t,x)
plaque(m,'tail',[(-.05,-.022),(.03,-.075),(.10,-.07),(.25,0),(.10,.07),(.03,.075),(-.05,.022)],(.08,0),lambda uv,h:qs[-1]-t*.02+np.outer(uv[:,0],t)+np.outer(uv[:,1],w)+np.outer(h,x),.045,lambda r,f,uv:mix(mix(K0,K2,sm(uv[:,0],-.05,.1)),L2,sm(r,.8,1)*sm(uv[:,0],-.03,.05)),16,(.75,1))
# pattes, veines de magma sur l'épaule et la cuisse
for l,x,y in(('legFL',.155,-.13),('legFR',-.155,-.13),('legBL',.165,.27),('legBR',-.165,.27)):
    m.peint(l,l,lambda p,n:mix(mix(K0,K1,sm(n[:,2],.1,1)),peau(p,n),sm(p[:,2],.10,.24)))
    s=1 if x>0 else -1; z0=.30 if y<0 else .33
    for k,(L,e) in enumerate(((.95,.011),(.62,.009))):
        dalle(m,l,l,0,lambda u,v:((x*.93,y+.03,z0-.048*k),(s*cos(L*(2*u-1)),sin(L*(2*u-1)),.22-.30*(2*u-1)**2+(2*v-1)*e/.09*(1-(2*u-1)**2))),9,2,lambda u,v:.004 if 0<u<1 else -.002,lambda u,v:ramp([L0,L1,L2,L1,L0],u),glow=1)
    for dx in(-.052,0,.052):
        c=V(x+dx,y-.135+abs(dx)*.4,.0); d=V(dx*3,-1,0); tube(m,l,[c+V(0,.02,.05),c+d*.035+V(0,0,.052),c+d*.075+V(0,0,.008)],[.026,.022,.002],[L0,L2,L3],6,4,rond=(0,0))
# ailes : bras, quatre doigts, membrane tendue entre eux
for w,s in(('wingL',1),('wingR',-1)):
    A=unit(V(.86,.12,.50)); Bc=V(0,.70,-.71); Bc=unit(Bc-A*(A@Bc)); Nw=np.cross(Bc,A); Nw=Nw*np.sign(Nw[2])
    def carte(uv,h):
        uv=np.atleast_2d(uv); a,b=uv[:,0],uv[:,1]; P=V(.10,.05,.575)+np.outer(a,A)+np.outer(b,Bc)+np.outer(h+.05*np.sin(np.clip(a,0,1.1)*2.6)-.12*np.clip(a-.45,0,1)**2-.25*b*b*(b>0),Nw); return P*[s,1,1]
    BRAS=[(-.02,.02),(.14,-.10),(.27,-.15),(.44,-.20)]; W_=V(.44,-.20)
    D=[[W_,(.66,-.20),(.88,-.13),(1.06,.0)],[W_,(.64,-.07),(.80,.10),(.90,.30)],[W_,(.56,.02),(.64,.22),(.66,.44)],[W_,(.45,.0),(.45,.20),(.41,.42)]]; COR=[(-.02,.02),(.02,.10),(.03,.20),(.03,.30)]
    ns,nt=7,7; C=[spline(d,33) for d in D]+[spline(COR,33)]; br=spline(BRAS,33)[::-1]
    for k in range(4):
        S=np.linspace(0,1,ns); TT=np.linspace(0,1,nt); uv=[];h=[];tt=[];ss=[]
        for t_ in TT:
            for q in S:
                te=t_*(1-(.30 if k<3 else .34)*4*q*(1-q)*(.45+.55*t_)); g=lambda c:V(np.interp(te*32,range(33),c[:,0]),np.interp(te*32,range(33),c[:,1]))
                p=g(C[k])*(1-q)+g(C[k+1])*q
                if k==3: p=p+(1-te)**2*(br[int(round(q*32))]-(br[0]*(1-q)+br[-1]*q))
                uv.append(p); h.append(-.045*sin(pi*q)*sin(pi*min(1,t_*.9))); tt.append(t_); ss.append(q)
        uv=np.array(uv);h=np.array(h);tt=np.array(tt);ss=np.array(ss); cc=ramp([(92,14,34),(168,26,36),(232,66,26),(255,150,34)],tt)*(1-.20*(np.abs(2*ss-1)**3))[:,None]
        for f in(1,-1): P=carte(uv,h+f*.003); pose(m,w,P,grille(nt,ns),cc if f>0 else cc*.95,vers=carte(uv,h+f*.02)-P)
    for d,r in zip(D,(.026,.023,.021,.019)): tube(m,w,carte(np.array(d),np.zeros(4)),[r,r*.85,r*.6,.005],[K1,K1,L0,L2],6,8,rond=(0,1))
    tube(m,w,carte(np.array(BRAS),np.zeros(4)),[.066,.048,.04,.036],[D1,D1,K1],9,8)
    q=carte(np.array([W_,W_+V(.01,-.05),W_+V(.045,-.10)]),np.zeros(3)); tube(m,w,q,[.028,.021,.002],[L0,L2,L3],6,5,rond=(0,0))
# tête agrandie autour de la nuque (allure plus forte)
C_=V(0,-.24,.76); m.parts=[(o,(p-C_)*1.13+C_,n,i,c,g) if o=='head' else (o,p,n,i,c,g) for o,p,n,i,c,g in m.parts]
fin(m,'dragon')
