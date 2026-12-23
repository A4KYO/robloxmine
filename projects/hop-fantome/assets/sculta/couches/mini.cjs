// node mini.cjs sortie.png icone|miniature
const{chromium}=require('playwright'),fs=require('fs'),path=require('path'),NM=process.env.NM||'/home/user/three/node_modules';
const[,,out,l,r='0.55',d='4.2',y='0.56']=process.argv;
(async()=>{const b=await chromium.launch({args:['--use-gl=swiftshader','--enable-unsafe-swiftshader']}),p=await b.newPage({viewport:{width:l=='icone'?512:1920,height:l=='icone'?512:1080},deviceScaleFactor:l=='icone'?2:1});
p.on('pageerror',e=>console.log(e.message));
await p.route('**/*',o=>{const u=new URL(o.request().url()).pathname,f=u.startsWith('/couches/')?(process.env.SORTIE||'/tmp/couches')+u.slice(8):u.startsWith('/node_modules/')?NM+u.slice(13):path.join(__dirname,u);
 fs.existsSync(f)&&fs.statSync(f).isFile()?o.fulfill({body:fs.readFileSync(f),contentType:f.endsWith('js')?'text/javascript':f.endsWith('json')?'application/json':f.endsWith('woff2')?'font/woff2':'text/html'}):o.fulfill({status:404,body:''})});
await p.goto(`http://vue.local/mini.html?k=${l}`);await p.waitForFunction('window.done',null,{timeout:50000});await p.screenshot({path:out});await b.close()})()
