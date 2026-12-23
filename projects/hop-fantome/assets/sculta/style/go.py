import re,subprocess,sys
C={'roux':(226,98,34),'roux2':(226,98,34),'blanc':(246,232,212),'blanc2':(246,232,212),'noir':(44,30,38),'corps':(120,150,214),'bord':(172,200,246),'lueur':(120,255,210),'ombre':(26,22,52)}
def go(n,mode):
    s=open('lib.sculta').read()+open(n+'.sculta').read()
    for p in re.findall(r'^([a-z]\w*__\w+)\s*=',s,re.M):
        k=p.split('__')[2]
        m={'flat':' | flat()','lisse':' | subsurf(1) | smooth(85)'}[mode] 
        if mode=='lisse' and '__noir' in p and 'head' in p: m=' | smooth(40)'
        s+='\n%s = %s%s | mat("%s", color=(%.3f,%.3f,%.3f))'%(p,p,m,k,*(c/255 for c in C[k]))
    r=subprocess.run(['sculta','eval','--strict','--scene','--no-fs','--out',f'{n}-{mode}.glb','--render',f'/tmp/pl/{n}-{mode}.png','--size','1100','--aa','-'],input=s,capture_output=True,text=True)
    print(n,mode,r.returncode,(r.stdout+r.stderr)[-500:] if r.returncode else re.findall(r'F=(\d+)',r.stdout))
for n in sys.argv[1:]:
    for m in('flat','lisse'): go(n,m)
