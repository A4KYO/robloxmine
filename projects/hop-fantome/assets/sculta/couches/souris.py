#os body 0 0.1 0.33
#os head 0 -0.2 0.45
#os tail 0 0.36 0.32
#os legFL 0.125 -0.12 0.28
#os legFR -0.125 -0.12 0.28
#os legBL 0.15 0.22 0.3
#os legBR -0.15 0.22 0.3
from pelage import *
G0,G1,G2=(66,52,104),(120,104,166),(178,164,214); C0,C1=(206,188,226),(255,246,255); P0,P1,P2=(150,62,112),(232,120,158),(255,184,200); N0,N1=(34,20,56),(62,38,90)
QP=[tuple(round(float(a),4) for a in v) for v in courbe([(0,.28,.33),(0,.42,.265),(.01,.56,.235),(.04,.69,.29),(.06,.755,.42),(.05,.73,.56),(.02,.68,.68),(.02,.69,.80),(.05,.76,.88)],20)]; QE=[round(1.2-.95*(j/19)**1.3,3) for j in range(20)]
m=Modele(f'''
corps = BR(0,0.17,0.345,0.37,0.50,0.37,8,0,0) | smooth_add(B(0,-0.09,0.33,0.30,0.32,0.31), 0.10, voxel_size=0.014) | smooth_add(T([(0,-0.08,0.36),(0,-0.18,0.44),(0,-0.26,0.52)], 0.12, [1.1,1,0.95]), 0.08, voxel_size=0.014) | decimate(faces=1300) | smooth(89)
tete = B(0,-0.29,0.61,0.43,0.40,0.37) | smooth_add(B(0,-0.37,0.55,0.41,0.26,0.22), 0.07, voxel_size=0.011) | smooth_add(T([(0,-0.40,0.565),(0,-0.55,0.54),(0,-0.67,0.525)], 0.115, [1.05,0.74,0.42]), 0.07, voxel_size=0.011) | decimate(faces=1800) | smooth(89)
truffe = B(0,-0.712,0.55,0.085,0.062,0.062,16) | smooth(89)
queue = T({QP}, 0.064, {QE}, 12) | smooth(89)
'''+''.join(f'''
legF{k} = T([({s*.10},-0.08,0.31),({s*.135},-0.10,0.19),({s*.135},-0.15,0.06)], 0.062, [1.25,0.85,0.8], 16) | smooth_add(B({s*.135},-0.185,0.045,0.125,0.17,0.085), 0.03, voxel_size=0.010) | smooth_add(B({s*.095},-0.255,0.034,0.046,0.08,0.055), 0.012, voxel_size=0.008) | smooth_add(B({s*.135},-0.27,0.034,0.046,0.08,0.055), 0.012, voxel_size=0.008) | smooth_add(B({s*.175},-0.255,0.034,0.046,0.08,0.055), 0.012, voxel_size=0.008) | decimate(faces=560) | smooth(89)
legB{k} = BR({s*.155},0.21,0.27,0.17,0.31,0.31,-20,0,0) | smooth_add(T([({s*.17},0.24,0.18),({s*.17},0.29,0.09),({s*.165},0.22,0.045)], 0.05, [1.15,0.85,0.9], 16), 0.05, voxel_size=0.011) | smooth_add(B({s*.165},0.13,0.042,0.125,0.25,0.08), 0.03, voxel_size=0.010) | smooth_add(B({s*.123},0.015,0.034,0.046,0.09,0.055), 0.012, voxel_size=0.008) | smooth_add(B({s*.165},0.0,0.034,0.046,0.09,0.055), 0.012, voxel_size=0.008) | smooth_add(B({s*.207},0.015,0.034,0.046,0.09,0.055), 0.012, voxel_size=0.008) | decimate(faces=640) | smooth(89)
''' for k,s in(('L',1),('R',-1))))
def poil(p,n): # dos clair, flancs violets, bas sombre
    return mix(mix(G0,G1,sm(p[:,2],.14,.40)),G2,sm(n[:,2],.25,1)*.7)
def ventre(p,n):
    c=poil(p,n); w=sm(-n[:,2]*.7-n[:,1]*.9*(p[:,1]<.1),.35,.75)*sm(-p[:,1],-.36,-.2); return mix(c,mix(C0,C1,sm(p[:,2],.2,.4)),w)
m.peint('corps','body',ventre)
def tete(p,n):
    c=mix(mix(G0,G1,sm(p[:,2],.44,.60)),G2,sm(n[:,2],.35,1)*.75)
    c=mix(c,mix(C0,C1,sm(p[:,2],.44,.54)),sm(-p[:,2]+.10*np.abs(p[:,0]),-.55,-.525))
    return mix(c,P1,sm(-p[:,1],.62,.70)*.7)
m.peint('tete','head',tete); m.base('truffe','head',[P0,P1,P2])
m.peint('queue','tail',lambda p,n:mix(mix(G1,P1,sm(p[:,1],.36,.52)),P2,sm(p[:,2],.45,.85))*(1-.10*(.5+.5*np.sin(p[:,1:2]*0))))
peau=lambda p,n:mix(P0,P1,sm(n[:,2],-.3,.7))
for l in('legFL','legFR'): m.peint(l,l,lambda p,n:mix(peau(p,n),poil(p,n),sm(p[:,2],.07,.12)))
for l in('legBL','legBR'): m.peint(l,l,lambda p,n:mix(peau(p,n),poil(p,n),sm(p[:,2],.075,.125)))
for k,s in(('L',1),('R',-1)):
    oreille(m,'head',[(s*.10,-.235,.70),(s*.20,-.225,.84),(s*.29,-.20,.97),(s*.355,-.165,1.09)],(s*.12,-1,.12),lambda t:np.interp(t,[0,.08,.2,.35,.5,.65,.8,.9,.96,1],[.07,.10,.145,.18,.192,.185,.15,.108,.066,0]),.34,.20,
        lambda p,n:mix(mix(G0,G1,sm(p[:,2],.70,.86)),G2,sm(p[:,2],.86,1.08)*.7),lambda t,u:mix(mix(P0,P1,sm(np.hypot(u,(t-.5)*1.9),.05,.7)),P2,sm(np.hypot(u,(t-.5)*1.9),.55,1.05)),13)
    oeil(m,'tete',s,.112,.625,.15,.085,.38,[(255,250,190),(255,120,190),(214,30,140)],(N1,N0))
    arcade(m,'tete',[(s*.035,.645),(s*.10,.675),(s*.165,.725),(s*.205,.775)],.036,.03,[G0,G1,G2])
    # joues : trois mèches couchées vers l'arrière
    for z,L,a in((.60,.23,.14),(.53,.21,-.10)):
        coulee(m,'head','tete',(0,-.29,.60),(s*.2,-.33,z),(s*.35,1,a),L,.062,.022,[G1,G2,C1],leve=.055,enf=.15)
    for l,x,y in(('legF'+k,.135,-.30),('legB'+k,.165,-.035)):
        for dx in(-.04,0,.04):
            yy=y+(.015 if dx else 0); lame(m,l,[(s*(x+dx),yy+.012,.036),(s*(x+dx),yy-.018,.03),(s*(x+dx),yy-.038,.012)],(0,-.3,1),.017,.015,[(214,190,214),(255,248,250)],'corne',6)
# houppe couchée
for x,L in((.045,.17),(-.045,.17),(0,.23)):
    coulee(m,'head','tete',(0,-.29,.60),(x,-.36,.8),(x*3,1,0),L,.045,.03,[G1,G2,C0],leve=.05,enf=.3)
fin(m,'souris')
