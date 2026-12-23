#os body 0 0 0.5
#os armL 0.14 0 0.55
#os armR -0.14 0 0.55
from forge import *
from math import sin, cos, pi, radians as R
W,P,I,D=(196,232,255),(138,170,255),(98,84,240),(48,28,150); N0,N1=(16,8,48),(50,28,120); G=[(30,190,240),(110,250,245),(240,255,255)]
m=Modele('''
corps = B(0,0.02,0.75,0.47,0.44,0.46,32) | smooth_add(B(0,0.02,0.52,0.36,0.31,0.38), 0.10, voxel_size=0.015) | smooth_add(T([(0,0.03,0.46),(0,0.06,0.32),(0.02,0.13,0.20),(0.05,0.25,0.12),(0.05,0.38,0.12),(0.01,0.48,0.20)], 0.16, [1,0.86,0.66,0.44,0.24,0.04]), 0.08, voxel_size=0.015) | decimate(faces=2000) | smooth(89)
flamme = T([(0,0.03,0.93),(0.0,0.05,1.0),(0.025,0.08,1.06),(0.075,0.09,1.10),(0.125,0.08,1.085)], 0.1, [1.15,0.8,0.55,0.32,0.06], 20) | smooth(89)
capuche = B(0,-0.045,0.74,0.50,0.40,0.485,32) | cut(B(0,-0.27,0.735,0.40,0.36,0.385,32)) | smooth(50)
visage = B(0,-0.05,0.735,0.42,0.37,0.40,32) | smooth(89)
'''+''.join(f'''
{n} = T([({s*.13},0.0,0.56),({s*.27},-0.02,0.50),({s*.33},-0.11,0.45),({s*.335},-0.19,0.455)], 0.06, [1.1,0.85,0.95,1.05], 18) | smooth_add(B({s*.335},-0.22,0.455,0.145,0.13,0.11,18), 0.03, voxel_size=0.012) | decimate(faces=560) | smooth(89)
''' for n,s in(('armL',1),('armR',-1))))
m.peint('corps','body',lambda p,n:ramp([D,I,I,P,P],(p[:,2]-.08)/.85)); m.base('capuche','body',[I,P,W]); m.base('visage','body',[N0,N0,N1])
for n in('armL','armR'): m.peint(n,n,lambda p,q:mix(P,I,sm(-p[:,1],.0,.24)))
for s in(1,-1):
    # yeux
    p,n=m.hit('visage',(s*.092,-1,.755),(0,1,0)); d=V(s*.92,.3,.5); q=p-unit(d-n*(d@n))*.08
    m.meche('body',q-n*.003,d,n,.178,.112,.03,[(70,40,190),(104,74,240)],0,'douce',.09*s)
    m.meche('body',q+unit(d)*.018+n*.005,d,n,.142,.078,.03,G,0,'large',.09*s,glow=1)
    m.meche('body',q+unit(d)*.045+n*.0165,d,n,.058,.034,.014,[(255,255,255)]*2,0,'douce',.09*s,glow=1)
m.peint('flamme','body',lambda p,n:mix(P,(150,245,255),sm(p[:,2]+p[:,0]*.5,.97,1.12)))
# voile : deux rangs de grands pans à plat
for r,(z,L,n) in enumerate(((.33,.25,8),(.47,.22,9))):
    m.rang('body','corps',(0,.03,z),[2*pi*(k+.5*(r%2))/n for k in range(n)],lambda a:(sin(a),-cos(a),0),lambda a:(sin(a)*.1,.1-cos(a)*.06,-1),L,.2-.02*r,.05,[I,(140,128,250),P] if r==0 else [(120,140,255),P,W],.05,enf=.014,var=.05,dos=r==0)
# mains : trois griffes lumineuses courtes
for n,s in(('armL',1),('armR',-1)):
    for k in(-1,0,1): m.meche(n,(s*.335+k*.042,-.262,.462),(k*.2,-1,-.2),(0,0,1),.095,.05,.05,G,-.3,'douce',glow=1)
print('fantome',m.tris(),'triangles'); m.json('fantome.json')
