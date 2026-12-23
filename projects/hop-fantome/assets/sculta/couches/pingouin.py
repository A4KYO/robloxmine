#os body 0 0 0.35
#os head 0 0 0.62
#os wingL 0.2 0 0.57
#os wingR -0.2 0 0.57
#os legFL 0.11 0 0.14
#os legFR -0.11 0 0.14
from outils_faune import *
D,B,C=(16,20,52),(38,56,120),(92,132,214); W0,W1=(176,206,240),(255,255,255); G0,G1,G2=(255,128,14),(255,184,30),(255,232,120)
m=Modele('''
corps = B(0,0.02,0.33,0.46,0.42,0.50,28) | smooth_add(B(0,-0.01,0.50,0.40,0.35,0.42), 0.12, voxel_size=0.015) | smooth_add(T([(0,0.10,0.20),(0,0.21,0.13),(0,0.30,0.075)], 0.10, [1,0.75,0.35]), 0.06, voxel_size=0.015) | decimate(faces=2150) | smooth(89)
tete = B(0,-0.03,0.80,0.33,0.34,0.30,28) | smooth_add(B(0,0.01,0.635,0.335,0.315,0.20), 0.11, voxel_size=0.012) | smooth_add(B(0,-0.17,0.785,0.13,0.12,0.11), 0.05, voxel_size=0.012) | decimate(faces=1750) | smooth(89)
'''+''.join(f'''
{n} = T([({s*.10},0.0,0.17),({s*.105},-0.02,0.07)], 0.062, [1.1,0.9], 16) | smooth_add(B({s*.115},-0.075,0.035,0.17,0.24,0.06), 0.03, voxel_size=0.01) | smooth_add(T([({s*.06},-0.1,0.036),({s*.05},-0.2,0.03)], 0.027, [1.1,1]), 0.018, voxel_size=0.01) | smooth_add(T([({s*.115},-0.1,0.036),({s*.12},-0.225,0.03)], 0.027, [1.1,1]), 0.018, voxel_size=0.01) | smooth_add(T([({s*.165},-0.1,0.036),({s*.19},-0.195,0.03)], 0.027, [1.1,1]), 0.018, voxel_size=0.01) | decimate(faces=480) | smooth(89)
''' for n,s in(('legFL',1),('legFR',-1))))
dos=lambda p,n:mix(mix(D,B,sm(p[:,2],.05,.5)),C,sm(n[:,2]*.6+n[:,1]*.45,.15,.95)*.8)
# plastron : bord net, resserré sous le menton
larg=lambda z:np.interp(z,[.0,.12,.32,.5,.62,.7],[.13,.17,.19,.168,.125,.09])
decoupe(m,'corps',lambda p:np.where(p[:,1]<.08,larg(p[:,2])-abs(p[:,0]),-1.),'ventre','manteau')
m.peint('manteau','body',dos)
m.peint('ventre','body',lambda p,n:mix(mix(W0,W1,sm(p[:,2]-abs(p[:,0])*.5,.02,.32)),G2,sm(p[:,2],.47,.64)*.95))
# tête : joues d'or, bord net en virgule
def joue(p):
    x,y,z=abs(p[:,0]),p[:,1]+.045,p[:,2]-.69; u=y*.45+z*.89; v=y*.89-z*.45
    return np.where(x>.03,1-(u/.125)**2-((v+.5*u*u*4)/(.052+.12*u))**2,-1.)
decoupe(m,'tete',joue,'or','crane')
m.peint('crane','head',lambda p,n:mix(mix(D,(26,36,86),sm(p[:,2],.64,.8)),(74,104,190),sm(n[:,2]*.8+n[:,1]*.3,.25,1)*.8))
m.peint('or','head',lambda p,n:mix(mix(G2,G1,sm(p[:,2],.60,.70)),G0,sm(p[:,2],.70,.80)))
# bec : arête sombre recourbée, lame orange dessous
tube(m,'head',[(0,-.17,.79),(0,-.26,.795),(0,-.345,.775),(0,-.395,.735)],[.05,.042,.026,.006],[(20,22,48),(44,48,86),(30,32,64)],plat=.85,seg=12,k=3)
tube(m,'head',[(0,-.17,.762),(0,-.26,.762),(0,-.345,.742),(0,-.372,.728)],[.046,.037,.02,.005],[G0,G1,G0],plat=.7,seg=12,k=3)
for s in(1,-1):
    oeil(m,'tete',s,.098,.822,.1,.048,[(255,255,240),(255,226,70),(255,150,10)],(6,8,26),.5)
    # sourcil d'or, prolongé en aigrette couchée
    P=[]
    for x,z in((.034,.822),(.075,.862),(.118,.892)): q,n=m.hit('tete',(s*x,-1,z),(0,1,0)); P.append(q+n*.006)
    P+=[V(s*.158,-.02,.935),V(s*.178,.09,.965),V(s*.185,.18,.965)]
    tube(m,'head',P,[.014,.024,.026,.027,.021,.003],[G0,G1,G1,G2],(0,0,1),.62,8,3)
    P=[]
    for x,y,z in((.10,-.10,.90),(.13,-.02,.90)): q,n=m.out('tete',(0,-.03,.78),(s*x,y+.03,z-.78)); P.append(q-n*.002)
    P+=[V(s*.163,.07,.905),V(s*.172,.145,.89)]
    tube(m,'head',P,[.012,.022,.02,.003],[G0,G1,G2],(0,0,1),.62,8,3)
    # aileron sculpté : lame effilée, liseré clair
    k='wingL' if s>0 else 'wingR'
    P=[(s*.165,0,.60),(s*.235,.0,.545),(s*.295,.012,.44),(s*.335,.03,.32),(s*.375,.055,.205),(s*.41,.075,.14)]
    def aile(p,n,s=s):
        c=mix(mix(D,B,sm(p[:,2],.14,.42)),C,sm(p[:,2]+.1*n[:,2],.42,.62)*.8); return mix(c,W0,sm(-n[:,0]*s-n[:,2]*.3,.3,.75)*.9)
    tube(m,k,P,[.075,.098,.104,.092,.064,.008],None,(0,1,0),.36,14,4,fn=aile)
for l,s in(('legFL',1),('legFR',-1)):
    m.peint(l,l,lambda p,n:mix((34,38,74),(76,84,140),sm(n[:,2],.3,1)))
    for x,y,dx in((.05,-.215,-.12),(.12,-.24,.03),(.19,-.21,.16)):
        tube(m,l,[(s*x,y+.015,.034),(s*(x+dx*.2),y-.03,.034),(s*(x+dx*.4),y-.05,.008)],[.019,.017,.004],[G0,G1,G2],seg=7,k=2)
fin(m,'pingouin')
