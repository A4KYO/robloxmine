// node vue.cjs sortie.png renard,fantome [rotation 0.55] [distance 4.2] [hauteur visée 0.56] : aperçu des modèles de /tmp/couches
const{chromium}=require('playwright'),fs=require('fs'),path=require('path'),NM=process.env.NM||'/home/user/three/node_modules';
const[,,out,l,r='0.55',d='4.2',y='0.56']=process.argv;
(async()=>{const b=await chromium.launch({args:['--use-gl=swiftshader','--enable-unsafe-swiftshader']}),p=await b.newPage({viewport:{width:Math.max(800,460*l.split(',').length),height:760}});
p.on('pageerror',e=>console.log(e.message));
await p.route('**/*',o=>{const u=new URL(o.request().url()).pathname,f=u.startsWith('/couches/')?(process.env.SORTIE||'/tmp/couches')+u.slice(8):u.startsWith('/node_modules/')?NM+u.slice(13):path.join(__dirname,u);
 fs.existsSync(f)&&fs.statSync(f).isFile()?o.fulfill({body:fs.readFileSync(f),contentType:f.endsWith('js')?'text/javascript':f.endsWith('json')?'application/json':'text/html'}):o.fulfill({status:404,body:''})});
await p.goto(`http://vue.local/vue.html?l=${l}&r=${r}&d=${d}&y=${y}`);await p.waitForFunction('window.done',null,{timeout:20000});await p.screenshot({path:out});await b.close()})()
