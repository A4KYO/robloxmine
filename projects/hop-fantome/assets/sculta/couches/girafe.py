#os body 0 0.06 0.42
#os head 0 -0.11 0.47
#os tail 0 0.25 0.47
#os legFL 0.085 -0.09 0.37
#os legFR -0.085 -0.09 0.37
#os legBL 0.085 0.21 0.37
#os legBR -0.085 0.21 0.37
from outils_faune import *
J0,J1,J2=(226,146,48),(255,204,96),(255,238,176); T0,T1=(126,50,18),(186,88,34); K0,K1=(48,24,34),(92,52,58); CR=(255,244,216)
m=Modele('''
corps = B(0,0.07,0.425,0.235,0.42,0.21,28) | smooth_add(B(0,-0.06,0.445,0.23,0.22,0.245), 0.08, voxel_size=0.012) | smooth_add(B(0,0.18,0.415,0.225,0.21,0.195), 0.06, voxel_size=0.012) | smooth_add(T([(0,-0.075,0.48),(0,-0.108,0.57)], 0.066, [1.3,0.72]), 0.06, voxel_size=0.012) | decimate(faces=800) | smooth(89)
tete = T([(0,-0.075,0.46),(0,-0.11,0.58),(0,-0.14,0.70),(0,-0.165,0.81)], 0.064, [1.2,0.97,0.84,0.8], 22) | smooth_add(B(0,-0.21,0.852,0.165,0.19,0.145), 0.04, voxel_size=0.010) | smooth_add(T([(0,-0.26,0.843),(0,-0.335,0.818),(0,-0.375,0.804)], 0.054, [1.05,0.86,0.86]), 0.035, voxel_size=0.010) | decimate(faces=1250) | smooth(89)
'''+''.join(f'''
{n} = T([({s*.052},{y},0.415),({s*x},{y},0.33),({s*x},{y+dy},0.20),({s*x},{y},0.095),({s*x},{y-.004},0.06),({s*x},{y-.012},0.0),({s*x},{y-.014},-0.03)], 0.05, [1.3,1.02,0.84,0.74,0.9,1.16,1.2], 12) | cut(box(1,1,1) | move(0,0,-0.5)) | smooth(60)
''' for n,s,x,y,dy in(('legFL',1,.085,-.09,-.012),('legFR',-1,.085,-.09,-.012),('legBL',1,.085,.21,.02),('legBR',-1,.085,.21,.02))))
robe=lambda p,n:mix(mix(J0,J1,sm(p[:,2],.1,.5)),J2,sm(n[:,2],.25,1)*.7)
m.peint('corps','body',lambda p,n:mix(robe(p,n),CR,sm(-n[:,2],.45,.9)*.8))
m.peint('tete','head',lambda p,n:mix(robe(p,n),CR,sm(-p[:,1]-(p[:,2]-.8)*1.2,.33,.37)*sm(p[:,2],.7,.74)))
def taches(os,coque,G,marge,rmax,haut):
    """polygones de Voronoï entre graines posées sur la peau : bandes claires régulières"""
    Q=[m.hit(coque,V(*c)+unit(V(*d))*(.105 if os=='head' else .3),-unit(V(*d))) for c,d in G]
    for j,(q,n) in enumerate(Q):
        x=unit(np.cross(n,V(0,0,1)) if abs(n[2])<.9 else V(1,0,0)); y=np.cross(n,x)
        P=np.c_[np.cos(2*pi*np.arange(8)/8+.4),np.sin(2*pi*np.arange(8)/8+.4)]*rmax
        for k,(o,_) in enumerate(Q):
            e=o-q; g=np.linalg.norm(e)
            if k==j or g>rmax*3 or n@_<-.2: continue
            e=V(e@x,e@y); e=unit(e); h=g/2-marge; N=[]
            for a,b in zip(P,np.roll(P,-1,0)):
                da,db=a@e-h,b@e-h
                if da<=0:N.append(a)
                if da*db<0:N.append(a+(b-a)*da/(da-db))
            P=F(N)
            if len(P)<3: break
        if len(P)<3: continue
        # coins à peine adoucis
        o=[]
        for a,b,c in zip(np.roll(P,1,0),P,np.roll(P,-1,0)): o+=[b+(a-b)*.2,b+(c-b)*.2]
        plaque(m,os,coque,q,n,x,o,haut,[T1,T1,T0],.002,jupe=.01,ann=(.5,1))
# taches du corps et du cou
G=[]
for y,dz,A in((-.10,.445,(66,118)),(-.02,.43,(34,84,132)),(.08,.425,(58,108)),(.17,.42,(28,80,128))):
    for a in A:
        for s in(1,-1): G.append(((0,y,dz),(s*sin(R(a)),.0 if y<.25 else .5,cos(R(a)))))
for s in(1,-1): G+=[((0,-.06,.47),(s*.55,-1,.12)),((0,-.05,.44),(s*.42,-1,-.42)),((0,.16,.42),(s*.55,1,.42)),((0,.16,.42),(s*.5,1,-.25))]
taches('body','corps',G,.008,.068,.005)
G=[]
for j,(y,z) in enumerate(((-.106,.578),(-.124,.642),(-.14,.702),(-.152,.76))):
    for a in((0,75,-75) if j%2 else (38,-38,112,-112)): G.append(((0,y,z),(sin(R(a)),-cos(R(a)),0)))
taches('head','tete',G,.0075,.05,.0045)
for s in(1,-1):
    oeil(m,'tete',s,.058,.866,.076,.039,[(255,255,230),(255,214,60),(255,130,20)],K0,.4,1.0)
    arcade(m,'tete',[(s*.016,.877),(s*.04,.892),(s*.067,.898)],[.009,.014,.004],[J0,J1,J2])
    q,n=m.hit('tete',(s*.023,-1,.830),(0,1,0)); plaque(m,'head','tete',q,n,(s,0,.6),disque(.012,.007,8),.003,[K0,K0],0,ann=(1,))
    P=[]
    for x,z in((0,.787),(.022,.784),(.038,.790)): h=m.hit('tete',(s*x,-1,z),(0,1,0)); P.append(h[0])
    tube(m,'head',P,[.0045,.005,.002],[K1,K1],(0,0,1),.8,6,2)
    # ossicônes à bout sombre et arrondi
    tube(m,'head',[(s*.04,-.185,.90),(s*.046,-.18,.945),(s*.05,-.172,.97),(s*.051,-.17,.99),(s*.051,-.17,1.0)],[.02,.015,.02,.02,.011],[J1,J1,T1,K1,K0,K0],seg=10,k=2)
    # oreilles en feuille
    tube(m,'head',[(s*.07,-.18,.875),(s*.12,-.165,.895),(s*.165,-.15,.905),(s*.2,-.14,.90)],[.014,.03,.026,.003],[J0,J1,J2],(0,-.45,1),.4,8,3)
    tube(m,'head',[(s*.095,-.182,.884),(s*.13,-.176,.896),(s*.165,-.162,.904)],[.004,.017,.003],[(214,120,96),(240,160,130)],(0,-.45,1),.35,6,2)
# crinière courte : une seule crête lisse, de la nuque au garrot
Y=[(.015,.515),(-.035,.60),(-.075,.68),(-.10,.76),(-.112,.83),(-.13,.89),(-.175,.918),(-.215,.92)]
tube(m,'head',[(0,y,z) for y,z in Y],[.012,.034,.036,.036,.037,.034,.026,.006],None,(0,1,.35),.42,8,2,fn=lambda p,n:mix(T0,(206,104,42),sm(n[:,1]+n[:,2]*.4,.3,1)))
# queue
tube(m,'tail',[(0,.21,.455),(0,.27,.445),(0,.302,.38),(0,.307,.31)],[.022,.016,.013,.012],[J1,J1,J0],seg=8,k=3)
tube(m,'tail',[(0,.306,.34),(0,.31,.29),(0,.312,.24),(0,.304,.185)],[.012,.03,.026,.002],[T1,T0,K0],plat=.8,seg=8,k=2)
for l,s,y in(('legFL',1,-.09),('legFR',-1,-.09),('legBL',1,.21),('legBR',-1,.21)):
    decoupe(m,l,lambda p:.058-p[:,2]-.12*(p[:,1]-y),'sabot','jambe')
    m.peint('jambe',l,lambda p,n:mix(mix(CR,J1,sm(p[:,2],.1,.26)),robe(p,n),sm(p[:,2],.2,.34))); m.peint('sabot',l,lambda p,n:mix(K0,K1,sm(p[:,2],.0,.07)))
    for z,a in((.295,78),(.235,28),(.215,125)):
        q,n=m.out(l,(s*.085,y,z),(s*sin(R(a)),-cos(R(a)),0)); w=2*pi*np.arange(6)/6
        plaque(m,l,l,q,n,(1,1,0),np.c_[np.cos(w)*.028,np.sin(w)*.033]*(1 if z>.29 else .8),.004,[T1,T1,T0],.001,jupe=.01,ann=(.5,1))
fin(m,'girafe')
