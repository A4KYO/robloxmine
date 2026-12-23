#os body 0 0.05 0.45
#os head 0 -0.12 0.66
#os wingL 0.13 0.03 0.6
#os wingR -0.13 0.03 0.6
#os tail 0 0.26 0.4
#os legFL 0.1 0.04 0.3
#os legFR -0.1 0.04 0.3
from aides_volants import *
B0,B1,B2,B3=(122,54,14),(212,118,20),(255,186,44),(255,224,120); W0,W1,W2=(214,190,160),(255,240,212),(255,254,248)
F0,F1,F2=(140,54,22),(182,82,26),(226,126,36); J0,J1,J2=(214,110,14),(255,178,26),(255,226,110); S0=(40,18,24); K=[(70,44,52),(38,24,34),(22,14,24)]
m=Modele('''
corps = BR(0,0.07,0.475,0.37,0.56,0.40,28,0,0,30) | smooth_add(BR(0,-0.06,0.51,0.38,0.32,0.40,10,0,0,28), 0.08, voxel_size=0.014) | smooth_add(T([(0,-0.06,0.58),(0,-0.13,0.68)], 0.14, [1.1,0.95]), 0.07, voxel_size=0.014) | decimate(faces=640) | smooth(89)
tete = B(0,-0.19,0.80,0.35,0.36,0.32,30) | smooth_add(B(0,-0.29,0.775,0.25,0.22,0.2), 0.06, voxel_size=0.012) | smooth_add(B(0,-0.12,0.72,0.31,0.27,0.26), 0.06, voxel_size=0.012) | decimate(faces=700) | smooth(89)
'''+''.join(f'''
{n} = BR({s*.105},0.035,0.33,0.155,0.20,0.27,-14,0,0,22) | decimate(faces=140) | smooth(89)
''' for n,s in(('legFL',1),('legFR',-1))))
m.peint('corps','body',lambda p,n: mix(mix(B0,B1,sm(p[:,2],.24,.46)),B2,sm(n[:,2],.2,1)*.85))
m.peint('tete','head',lambda p,n: mix(mix(W0,W1,sm(p[:,2],.6,.78)),W2,sm(n[:,2],.0,.9)))
# poitrail : trois rangs larges ; collerette blanche par-dessus
for z,L,sp,k,c in((.41,.17,58,5,[B0,B1,B1]),(.505,.17,68,6,[B1,B2,B2]),(.60,.18,74,7,[B1,B2,B3])):
    rangs(m,'body','corps',(0,-.03,z),[R(a) for a in np.linspace(-sp,sp,k)],L,.155,.05,c)
for z,L,k,sp in((.655,.21,9,160),(.72,.17,8,150)):
    rangs(m,'head','tete',(0,-.15,z),[R(a) for a in np.linspace(-sp,sp,k)],L,.15,.055,[W0,W1,W2],evase=.35,ecart=.10,enf=.02)
# huppe : cinq plumes couchées vers l'arrière
for x,y,L in((.085,-.13,.2),(-.085,-.13,.2),(.045,-.17,.24),(-.045,-.17,.24),(0,-.2,.29)):
    h=m.out('tete',(x*.6,y,.78),(x*1.6,.05,1)); m.meche('head',h[0]-h[1]*.022,(x*1.5,1,.34),h[1],L,.105,.06,[W1,W2,B3],.10,'sobre',dos=True)
# bec crochu, cire et mandibule
bec=lambda t,a,p,n: mix(ramp([J1,J2,J1,J0],t),(120,52,16),sm(t,.8,1))*(1-.0*t)[:,None]
tube(m,'head',[(0,-.33,.785),(0,-.40,.79),(0,-.465,.765),(0,-.497,.71),(0,-.487,.645)],[.066,.066,.054,.032,.003],bec,10,10,1.0,rond=(0,0),forme=lambda a:1-.10*np.abs(np.cos(a))**3)
tube(m,'head',[(0,-.34,.725),(0,-.40,.713),(0,-.445,.70)],[.046,.036,.012],[J0,J1,J0],8,4,.6,rond=(0,1))
for s in(1,-1):
    tube(m,'head',[(s*.03,-.385,.822),(s*.043,-.40,.808),(s*.048,-.412,.79)],[.004,.009,.004],[S0,S0],5,3,rond=(0,0))
    oeil(m,'head','tete',s,.093,.80,.86,[(190,250,255),(60,200,255),(10,120,240)],[S0,S0],0,arcade=0)
    sourcil(m,'head','tete',s,[(.028,.815),(.07,.838),(.112,.862),(.142,.88)],[.014,.026,.024,.010],[B1,B2,B3],plat=.6)
# ailes : plan (envergure a, corde b) incliné, légère courbure ; trois rangs ordonnés sur les deux faces
for w,s in(('wingL',1),('wingR',-1)):
    A=unit(V(.90,.08,.46)); Bc=V(.0,.64,-.77); Bc=unit(Bc-A*(A@Bc)); Nw=np.cross(Bc,A); Nw=Nw*np.sign(Nw[2])
    def carte(uv,h):
        a,b=uv[:,0],uv[:,1]; P=V(.095,.0,.60)+np.outer(a,A)+np.outer(b,Bc)+np.outer(h+.05*np.sin(np.clip(a,0,1.1)*2.6)-.10*np.clip(a-.45,0,1)**2-.28*b*b*(b>0),Nw); return P*[s,1,1]
    bras=lambda u: spline([(0,.02),(.16,-.045),(.33,-.085),(.47,-.055)],41)[int(round(np.clip(u,0,1)*40))]
    ang=lambda u: R(96-84*np.clip(u,0,1)**1.7)
    # rémiges : 7 primaires, 6 secondaires
    N_=11
    for k in range(N_):
        u=k/(N_-1); q=bras(u); L=.30+.23*sin(min(1,u*1.12)*pi/2)**2+(.03 if .6<u<.95 else 0)
        plume(m,w,carte,q[0],q[1]+.01,ang(u),L,.155,0,[F0,F0,F1,F2],.028,roulis=.12)
    for f in(1,-1):
        for k in range(8): # grandes couvertures
            u=k/7; q=bras(u*.97); plume(m,w,carte,q[0],q[1]+.03,ang(u*.93),.215+.09*u,.145,f*.019,[B1,B2,B3],.024,roulis=.12*f)
        for k in range(6): # petites couvertures
            u=k/5; q=bras(u*.93); plume(m,w,carte,q[0],q[1]+.016,ang(u*.88),.13+.06*u,.15,f*.035,[W0,W1,W2],.024,roulis=.12*f)
    P=[carte(np.array([bras(u)]),np.zeros(1))[0] for u in(0,.2,.45,.7,.9,1)]
    P.append(carte(np.array([[.56,-.02]]),np.zeros(1))[0]); tube(m,w,P,[.062,.056,.048,.042,.034,.026,.006],[B2,W1,W2,W2],8,9,.8,tuple(np.abs(Bc)*[0,1,-1]),rond=(0,1))
# queue : éventail de sept rectrices et rang de couvertures
def ct(uv,h):
    a,b=uv[:,0],uv[:,1]; D=unit(V(0,1,-.12)); U=unit(V(0,.12,1)); return V(0,.27,.40)+np.outer(a,V(1,0,0))+np.outer(b,D)+np.outer(h-1.1*a*a,U)
for k in range(7):
    e=(k-3)/3; plume(m,'tail',ct,.05*e,0,R(90-34*e),.40-.05*abs(e),.125,-.004*abs(k-3),[W0,W1,W2],.024,roulis=.0)
for f in(1,):
    for k in range(5):
        e=(k-2)/2; plume(m,'tail',ct,.045*e,-.06,R(90-30*e),.25-.03*abs(e),.13,f*(.017-.003*abs(k-2)),[B0,B1,B2],.028,deux=True)
tube(m,'tail',[(0,.17,.415),(0,.25,.405),(0,.33,.392)],[.11,.075,.025],[B1,B1,B1],10,5,.7)
# pattes : culotte de plumes, tarse, serres
for l,s in(('legFL',1),('legFR',-1)):
    m.peint(l,l,lambda p,n: mix(mix(B0,B1,sm(p[:,2],.2,.4)),B2,sm(n[:,2],.0,1)*.7)); x=s*.112
    for k in range(4):
        a=k*pi/2-pi/2; h=m.out(l,(s*.105,.035,.30),(cos(a),sin(a),-.05)); m.meche(l,h[0]-h[1]*.02,(cos(a)*.0-h[1][0]*.35,-h[1][1]*.35,-1),h[1],.15,.11,.04,[B0,B1,B2],.0,'sobre')
    tube(m,l,[(x,.03,.24),(x,.015,.14),(x,-.005,.065)],[.034,.032,.042],[J0,J1,J1],8,4,rond=(0,1))
    for a,L in((-36,.10),(0,.115),(36,.10),(180,.075)):
        a=R(a); d=V(sin(a),-cos(a),0); c=V(x,-.005,0); r=.026
        tube(m,l,[c+V(0,0,.055),c+d*L*.6+V(0,0,.05),c+d*L+V(0,0,.036)],[.03,.029,.028],[J1,J1,J2],6,3,rond=(0,1))
        tube(m,l,[c+d*(L-.005)+V(0,0,.042),c+d*(L+.045)+V(0,0,.042),c+d*(L+.078)+V(0,0,.004)],[.022,.018,.002],K,5,5,rond=(0,0))
fin(m,'aigle')
