extends RefCounted
const V3=preload("res://scripts/rewards/minimal_character_snapshot_v3.gd")
const Browser=preload("res://scripts/rewards/minimal_v3_browser_storage.gd")
static func descriptor(body:Dictionary)->Dictionary:
	return {"namespace":body.current.profile_namespace,"profile":body.current.character_id,"epoch":body.epoch,"key":String(body.epoch).sha256_text()}
static func root(d:Dictionary)->String:
	return CharacterSaveStorage.compact_root().path_join(d.namespace).path_join(d.key)
static func valid(d:Dictionary)->bool:
	return d.has_all(["namespace","profile","epoch","key"]) and d.namespace is String and d.profile is String and d.epoch is String and d.key is String and V3.V1._id(d.epoch) and d.epoch.length()<=256 and d.namespace in ["normal","dev_normal"] and d.profile==("prod_vaelis_thorn" if d.namespace=="normal" else "dev_vaelis_thorn") and d.key==String(d.epoch).sha256_text()
static func matches(d:Dictionary,text:String,source:CombatCharacterDefinitionResource)->bool:
	if not valid(d):return false
	var decoded:=V3.decode(text,source,d.profile,d.namespace)
	return decoded.success and descriptor(decoded.snapshot.copy())==d
static func from_head(text:String,scope:String,key:String)->Dictionary:
	# Listing is untrusted metadata. Full cold verification is mandatory on selection.
	if text.is_empty() or text.to_utf8_buffer().size()>65536:return {}
	var parser:=JSON.new()
	if parser.parse(text)!=OK:return {}
	var outer:Variant=parser.data
	if not outer is Dictionary or not outer.get("body") is String or outer.get("sha256")!=String(outer.body).sha256_text():return {}
	if parser.parse(outer.body)!=OK:return {}
	var h:Variant=V3.Contract._normalize_json_numbers(parser.data)
	if not h is Dictionary or not h.has_all(["namespace","profile","epoch","sequence"]) or not V3.V6._uint(h.sequence) or h.sequence<1:return {}
	var d:={"namespace":h.namespace,"profile":h.profile,"epoch":h.epoch,"key":key}
	if not valid(d) or d.namespace!=scope:return {}
	d["sequence"]=h.sequence
	return d
static func windows_list()->Dictionary:
	var rows:=[]
	for scope:String in ["normal","dev_normal"]:
		var base:=CharacterSaveStorage.compact_root().path_join(scope)
		if not CharacterSaveStorage.valid_compact_root(base.path_join("0".repeat(64))):return {"success":false,"reason":"catalog_root_unavailable"}
		if not DirAccess.dir_exists_absolute(base):continue
		var dir:=DirAccess.open(base)
		if dir==null:return {"success":false,"reason":"catalog_unavailable"}
		for key:String in dir.get_directories():
			if key.length()!=64 or not key.is_valid_hex_number(false):continue
			if not CharacterSaveStorage.valid_compact_root(base.path_join(key)):
				rows.append({"descriptor":{},"label":"Unavailable compact location · "+key.left(10)});continue
			var path:=base.path_join(key).path_join("head.bin")
			var f:=FileAccess.open(path,FileAccess.READ)
			var d:={}
			if f!=null and f.get_length()<=65536:d=from_head(f.get_as_text(),scope,key)
			rows.append({"descriptor":d,"label":("Vaelis Thorn · "+scope+" · "+key.left(10)+" · checkpoint "+str(int(d.sequence))) if not d.is_empty() else "Unavailable compact character · "+key.left(10)})
	return {"success":true,"rows":rows}
static func begin_browser()->String:
	var ticket:="catalog_"+Crypto.new().generate_random_bytes(12).hex_encode()
	JavaScriptBridge.eval("window.arenaV3CatalogJobs=window.arenaV3CatalogJobs||{};window.arenaV3CatalogJobs["+JSON.stringify(ticket)+"]=null;",true)
	var script:="""(async()=>{try{if(!indexedDB.databases)throw Error('catalog_enumeration_unavailable');const rows=[];for(const info of await indexedDB.databases()){const m=/^itank-arena-compact-v3-(normal|dev-normal)-([a-f0-9]{64})$/.exec(info.name||'');if(!m)continue;const scope=m[1].replace('-','_');let head='';try{const db=await new Promise((r,j)=>{const q=indexedDB.open(info.name,1);q.onupgradeneeded=()=>{q.transaction.abort();j(Error('catalog_changed'));};q.onerror=()=>j(q.error);q.onsuccess=()=>r(q.result);});try{const t=db.transaction('characters','readonly');head=await new Promise((r,j)=>{const q=t.objectStore('characters').get(scope==='normal'?'prod_vaelis_thorn':'dev_vaelis_thorn');q.onsuccess=()=>r(q.result?.head||'');q.onerror=()=>j(q.error);});}finally{db.close();}}catch{}rows.push({scope,key:m[2],head});}if(Object.hasOwn(window.arenaV3CatalogJobs,TICKET))window.arenaV3CatalogJobs[TICKET]={success:true,rows};}catch(e){if(Object.hasOwn(window.arenaV3CatalogJobs,TICKET))window.arenaV3CatalogJobs[TICKET]={success:false,reason:e.message};}})();"""
	JavaScriptBridge.eval(script.replace("TICKET",JSON.stringify(ticket)),true)
	return ticket
static func cancel_browser(ticket:String)->void:
	if not ticket.is_empty():JavaScriptBridge.eval("delete window.arenaV3CatalogJobs["+JSON.stringify(ticket)+"]",true)
static func poll_browser(ticket:String)->Dictionary:
	var raw:Variant=JSON.parse_string(str(JavaScriptBridge.eval("JSON.stringify(window.arenaV3CatalogJobs["+JSON.stringify(ticket)+"]??null)")))
	if raw==null:return {"state":"pending"}
	cancel_browser(ticket)
	if not raw is Dictionary or not raw.get("success",false):return {"success":false,"reason":"catalog_unavailable"}
	var rows:=[]
	for row:Dictionary in raw.rows:
		var d:=from_head(row.head,row.scope,row.key)
		rows.append({"descriptor":d,"label":("Vaelis Thorn · "+row.scope+" · "+row.key.left(10)+" · checkpoint "+str(int(d.sequence))) if not d.is_empty() else "Unavailable compact character · "+row.key.left(10)})
	return {"success":true,"rows":rows}
