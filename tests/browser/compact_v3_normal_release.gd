extends Node
var _catalog_callback:JavaScriptObject
var _failed_load_callback:JavaScriptObject
var _probe:Node
func _ready()->void:
	if OS.has_feature("web"):
		_catalog_callback=JavaScriptBridge.create_callback(_catalog_probe)
		JavaScriptBridge.get_interface("window").arena46nCatalogCall=_catalog_callback
		_failed_load_callback=JavaScriptBridge.create_callback(_failed_load_probe)
		JavaScriptBridge.get_interface("window").arena46nFailedLoadCall=_failed_load_callback
	call_deferred("_run")
func _catalog_probe(_arguments:Array)->void:
	var catalog=preload("res://scripts/rewards/compact_v3_character_catalog.gd")
	var ticket:String=catalog.begin_browser()
	var result:Dictionary
	for i in range(1000):
		result=catalog.poll_browser(ticket)
		if result.get("state")!="pending":break
		await get_tree().process_frame
	JavaScriptBridge.eval("window.arena46nCatalogResult="+JSON.stringify(result,"",true,true),true)
func _failed_load_probe(arguments:Array)->void:
	var epoch:String=str(arguments[0]);var c:Node=_probe.controller
	var before:Dictionary=_probe.body();var session:Dictionary=c._session.get_state_snapshot()
	for i in range(c._rows.size()):
		if c._rows[i].descriptor.get("epoch")==epoch:c._list.select(i);break
	await _probe.pointer(c._buttons.Load)
	for i in range(1000):
		c._poll_browser_persistence()
		if not c._failed.is_empty():break
		await get_tree().create_timer(0.01).timeout
	var rejected:bool=not c._failed.is_empty() and c._selected.epoch==before.epoch
	await _probe.pointer(c._cancel)
	var unchanged:bool=c._failed.is_empty() and _probe.body()==before and c._session.get_state_snapshot()==session
	JavaScriptBridge.eval("window.arena46nFailedLoadResult="+JSON.stringify({"rejected":rejected,"unchanged":unchanged}),true)
func _run()->void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval(FileAccess.get_file_as_string("res://scripts/rewards/minimal_v3_browser_store.js"),true)
		# Test-only fault injection aborts real IDB writes in this isolated origin.
		# Production bridge keeps its production fault endpoint disabled.
		JavaScriptBridge.eval("""(()=>{const api=ArenaV3Browser,names=new Map(),faults=new Map(),create=api.create,fault=api.fault,put=IDBObjectStore.prototype.put;api.create=function(name){const h=create(name);names.set(h,name);return h;};api.fault=function(h,value){const name=names.get(h);if(name?.startsWith('itank-arena-compact-v3-')){faults.set(name,!!value);return true;}return fault(h,value);};IDBObjectStore.prototype.put=function(...args){const r=put.apply(this,args);if(faults.get(this.transaction.db.name))this.transaction.abort();return r;};})();""",true)
	var probe:=preload("res://tests/compact_v3_normal_probe.gd").new();_probe=probe;add_child(probe)
	var query:Variant=JavaScriptBridge.eval("new URLSearchParams(location.search).get('resume_epoch')||''") if OS.has_feature("web") else ""
	var result:Dictionary
	if str(query)!="":
		probe.desired_epoch=str(query);await probe.open_scene("normal",false)
		result={"success":probe.failures.is_empty(),"assertions":probe.assertions,"failures":probe.failures}
	else:result=await probe.run()
	if result.success:
		result["selected"]=probe.controller._selected.duplicate(true)
		result["current"]=probe.body()
	if OS.has_feature("web"):JavaScriptBridge.eval("window.arena46kResult="+JSON.stringify(result,"",true,true),true)
	print("46N_RELEASE_RESULT ",JSON.stringify(result))
