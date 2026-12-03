// Original MIT stdio bridge for the existing SocialMediaScraper client.
// JSON-RPC framing follows the client's MIT original consumer example.
// It exposes only offline tools; no provider SDK or data API is implemented here.
'use strict';
const {spawn} = require('node:child_process');
const allowed = new Set(['search_operations','inspect_operation','preview_request']);
const [server, tool, json] = process.argv.slice(2);
function fail(message) {console.error(message);process.exitCode=1;}
async function main() {
  if (!allowed.has(tool)) throw Error('Only search_operations, inspect_operation and preview_request are allowed');
  if (process.platform !== 'linux') throw Error('This integration version is verified and supported only on Linux');
  if (Number(process.versions.node.split('.')[0]) < 20) throw Error('Node >=20 is required');
  if (!server || server.length>4096 || process.argv.length!==5) throw Error('Pass trusted installed server executable, offline tool and one JSON argument record');
  let args;try {args=JSON.parse(json);}catch {throw Error('Arguments must be valid JSON');}
  if (!args || Array.isArray(args) || typeof args!=='object') throw Error('Arguments must be a JSON object');
  const child=spawn(server,[],{shell:false,stdio:['pipe','pipe','pipe'],env:{PATH:process.env.PATH||'',LANG:'C.UTF-8',SOCIALMEDIASCRAPER_ENABLE_PAID_REQUESTS:'false',SOCIALMEDIASCRAPER_PROCESS_BUDGET_USD:'0'}});
  let sequence=0,buffer='',total=0,closed=false,transportError;
  const pending=new Map();
  function rejectAll(error) {transportError=error;for(const p of pending.values()){clearTimeout(p.timer);p.reject(error);}pending.clear();}
  child.on('error',()=>rejectAll(Error('Could not launch the installed MCP executable')));
  const exited=new Promise(resolve=>child.once('close',(code,signal)=>{closed=true;rejectAll(Error('MCP process closed before its reply'));resolve({code,signal});}));
  child.stdin.on('error',()=>rejectAll(Error('MCP input pipe closed')));
  // Drain but do not publish stderr: the bridge never needs provider secrets.
  child.stderr.on('data',()=>{});
  child.stdout.setEncoding('utf8');
  child.stdout.on('data',chunk=>{
    total+=Buffer.byteLength(chunk);
    if(total>4*1024*1024){rejectAll(Error('MCP output exceeded 4MiB'));child.kill();return;}
    buffer+=chunk;
    let newline;
    while((newline=buffer.indexOf('\n'))>=0){
      const line=buffer.slice(0,newline);buffer=buffer.slice(newline+1);if(!line.trim())continue;
      let message;try{message=JSON.parse(line);}catch{rejectAll(Error('MCP stdout was not JSON-RPC'));child.kill();return;}
      const p=pending.get(message.id);if(!p)continue;
      pending.delete(message.id);clearTimeout(p.timer);
      if(message.error)p.reject(Error('MCP rejected the protocol request'));else p.resolve(message.result);
    }
  });
  function rpc(method,params){
    if(transportError)return Promise.reject(transportError);
    const id=++sequence;return new Promise((resolve,reject)=>{
      const timer=setTimeout(()=>{pending.delete(id);reject(Error('Local MCP reply timed out after 15 seconds'));child.kill();},15000);
      pending.set(id,{resolve,reject,timer});child.stdin.write(JSON.stringify({jsonrpc:'2.0',id,method,params})+'\n');
    });
  }
  let primaryFailure=false;
  try {
    const hello=await rpc('initialize',{protocolVersion:'2025-11-25',capabilities:{},clientInfo:{name:'socialmediascraper-nushell-bridge',version:'0.1.0'}});
    if(hello?.serverInfo?.name!=='socialmediascraper-mcp' || hello.serverInfo.version!=='0.1.0')throw Error('Expected the fixed SocialMediaScraper client protocol serverInfo 0.1.0');
    child.stdin.write(JSON.stringify({jsonrpc:'2.0',method:'notifications/initialized'})+'\n');
    const result=await rpc('tools/call',{name:tool,arguments:args});
    let output;try{output=JSON.parse(result.content.find(x=>x.type==='text').text);}catch{throw Error('MCP tool did not return its expected JSON record');}
    if(result.isError || output.ok!==true)throw Error(typeof output.error==='string'?output.error:'Offline MCP tool rejected the input');
    if(output.request_sent!==false)throw Error('Expected an offline result with request_sent=false');
    return output;
  } catch(error) {
    primaryFailure=true;throw error;
  } finally {
    child.stdin.end();const timer=setTimeout(()=>{if(!closed)child.kill('SIGKILL');},2000);
    const result=await exited;clearTimeout(timer);
    for(const p of pending.values())clearTimeout(p.timer);
    if(!primaryFailure && (result.code!==0 || result.signal!==null))throw Error('Installed MCP process did not exit cleanly');
  }
}
main().then(value=>console.log(JSON.stringify(value))).catch(error=>fail(error.message));
