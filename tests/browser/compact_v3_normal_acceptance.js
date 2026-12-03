module.exports=async({evaluate,call,tab,createTab,url,web,check,fs,path,delay})=>{
 const current=await evaluate('arena46kResult.current'),selected=await evaluate('arena46kResult.selected');
 const db='itank-arena-compact-v3-normal-'+selected.key,profile='prod_vaelis_thorn';
 const transport=`async function(h,op,a){const job=ArenaV3Browser.request(h,op,JSON.stringify(a));if(!job)throw Error('queue_failed');for(let i=0;i<2000;i++){const r=JSON.parse(ArenaV3Browser.poll(h,job));if(r.state!=='pending')return r;await new Promise(r=>setTimeout(r,5));}throw Error('transport_timeout');}`;
 await evaluate(`window.tx46n=${transport};window.h46n=ArenaV3Browser.create(${JSON.stringify(db)});`);
 const snapshot=await evaluate(`tx46n(h46n,'snapshot',{profile:${JSON.stringify(profile)}})`);check(snapshot.success&&snapshot.row,'Selected actual production-shaped row exists');
 const lock=await evaluate(`tx46n(h46n,'acquire',{profile:${JSON.stringify(profile)},owner:'owner_46n_a'})`);check(lock.success,'Actual Web Lock ownership');
 fs.writeFileSync(path.join(web,'peer.html'),'<!doctype html><title>Isolated 46N peer</title>');
 const peer=await createTab();await call('Page.navigate',{url:new URL('peer.html',url).href},peer.sid);await delay(200);
 const script=fs.readFileSync(path.join(web,'../scripts/rewards/minimal_v3_browser_store.js'),'utf8');
 await evaluate(script,peer.sid);await evaluate(`window.tx46n=${transport};window.h46n=ArenaV3Browser.create(${JSON.stringify(db)});`,peer.sid);
 const denied=await evaluate(`tx46n(h46n,'acquire',{profile:${JSON.stringify(profile)},owner:'owner_46n_b'})`,peer.sid);check(!denied.success&&denied.reason==='profile_in_use','Second actual tab cannot own the selected instance concurrently');
 const other=await evaluate(`(async()=>{for(const info of await indexedDB.databases()){if(!info.name?.startsWith('itank-arena-compact-v3-normal-')||info.name===${JSON.stringify(db)})continue;const d=await new Promise((r,j)=>{const q=indexedDB.open(info.name,1);q.onsuccess=()=>r(q.result);q.onerror=()=>j(q.error);});const row=await new Promise((r,j)=>{const q=d.transaction('characters','readonly').objectStore('characters').get('prod_vaelis_thorn');q.onsuccess=()=>r(q.result);q.onerror=()=>j(q.error);});d.close();if(row?.head&&row?.current)return row;}return null;})()`);
 check(other,'Another independently verified real character is present');
 const swapped=await evaluate(`tx46n(h46n,'publish',${JSON.stringify({profile,owner:'owner_46n_a',expected:snapshot.row.head,head:other.head,text:other.current})})`);
 check(!swapped.success&&swapped.reason==='selected_instance_epoch_mismatch','Production browser publication rejects valid other-character epoch');
 const changedHead=JSON.parse(snapshot.row.head),claimed=JSON.parse(changedHead.body);claimed.commit_id='rejected_stale_probe';changedHead.body=JSON.stringify(claimed);
 changedHead.sha256=await evaluate(`(async()=>Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256',new TextEncoder().encode(${JSON.stringify(changedHead.body)}))),x=>x.toString(16).padStart(2,'0')).join(''))()`);
 const staleHead=await evaluate(`tx46n(h46n,'publish',${JSON.stringify({profile,owner:'owner_46n_a',expected:'stale_expected_head',head:JSON.stringify(changedHead),text:snapshot.row.current})})`);
 check(!staleHead.success&&staleHead.reason==='stale_expected_head','Stale expected head rejected before storage write');
 const intact=await evaluate(`tx46n(h46n,'snapshot',{profile:${JSON.stringify(profile)}})`);check(JSON.stringify(intact.row)===JSON.stringify(snapshot.row),'Rejected epoch/stale requests leave exact acknowledged bytes intact');
 const exact={profile,owner:'owner_46n_a' ,expected:snapshot.row.head,head:snapshot.row.head,text:snapshot.row.current};
 const retry=await evaluate(`tx46n(h46n,'publish',${JSON.stringify(exact)})`);check(retry.success&&retry.outcome==='exact_retry','Exact retry does not replay character effects');
 const stale={...exact,expected:'stale',head:snapshot.row.head,text:snapshot.row.current+' '};
 const rejected=await evaluate(`tx46n(h46n,'publish',${JSON.stringify(stale)})`);check(!rejected.success,'Changed candidate bytes rejected');
 check(await evaluate(`ArenaV3Browser.fault(h46n,'quota')`)===true,'Test-only release harness fault injector installed');
 await evaluate(`ArenaV3Browser.fault(h46n,'')`);
 await evaluate(`tx46n(h46n,'release',{profile:${JSON.stringify(profile)},owner:'owner_46n_a'})`);
 await call('Page.bringToFront',{},tab.sid);
 await call('Page.navigate',{url:url+'&resume_epoch='+encodeURIComponent(selected.epoch)},tab.sid);
 let resumed;for(let i=0;i<1200;i++){resumed=await evaluate('window.arena46kResult||null');if(resumed)break;await delay(100);}
 check(resumed&&resumed.success,'Cold page restart loads exact selected epoch');
 check(JSON.stringify(resumed.current)===JSON.stringify(current),'Cold page restart preserves complete current state and evidence');
 const otherBody=JSON.parse(JSON.parse(other.current).body_json),otherName='itank-arena-compact-v3-normal-'+await evaluate(`(async()=>Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256',new TextEncoder().encode(${JSON.stringify(otherBody.epoch)}))),x=>x.toString(16).padStart(2,'0')).join(''))()`);
 const writeFixture=async row=>evaluate(`new Promise((r,j)=>{const q=indexedDB.open(${JSON.stringify(otherName)},1);q.onerror=()=>j(q.error);q.onsuccess=()=>{const d=q.result,t=d.transaction('characters','readwrite');t.objectStore('characters').put(${JSON.stringify(row)});t.oncomplete=()=>{d.close();r(true);};t.onabort=()=>j(t.error);};})`);
 await writeFixture({...other,current:'damaged disposable current',replica:'damaged disposable replica'});
 await evaluate(`window.arena46nFailedLoadResult=null;arena46nFailedLoadCall(${JSON.stringify(otherBody.epoch)})`);
 let failedLoad;for(let i=0;i<1000;i++){failedLoad=await evaluate('window.arena46nFailedLoadResult');if(failedLoad)break;await delay(20);}
 check(failedLoad?.rejected&&failedLoad?.unchanged,'Failed actual LOAD and CANCEL preserve previously admitted character/session');
 await writeFixture(other); // Restore exact captured fixture bytes; not a game recovery claim.
 const catalog=async()=>{await evaluate('window.arena46nCatalogResult=null;arena46nCatalogCall()');for(let i=0;i<500;i++){const r=await evaluate('window.arena46nCatalogResult');if(r)return r;await delay(20);}throw Error('catalog_timeout');};
 await evaluate(`new Promise((r,j)=>{const q=indexedDB.open('itank-arena-compact-v3-normal-'+'0'.repeat(64),1);q.onupgradeneeded=()=>q.result.createObjectStore('characters',{keyPath:'profile'});q.onsuccess=()=>{q.result.close();r(true);};q.onerror=()=>j(q.error);})`);
 const discovered=await catalog();check(discovered.success&&discovered.rows.some(x=>!Object.keys(x.descriptor).length),'Incomplete creation listed unavailable without replacement');
 check(discovered.rows.some(x=>x.descriptor.epoch===selected.epoch),'Catalog reconstructs acknowledged instance from actual stores');
 await evaluate('window.saved46nDatabases=indexedDB.databases;indexedDB.databases=undefined');const unavailable=await catalog();await evaluate('indexedDB.databases=saved46nDatabases');
 check(!unavailable.success,'Unavailable browser enumeration fails explicitly');
 check(JSON.stringify(await evaluate('arena46kResult.current'))===JSON.stringify(current),'Catalog errors never change the admitted character');
 await call('Target.closeTarget',{targetId:peer.target});
};
