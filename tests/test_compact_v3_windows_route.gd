extends RefCounted
const Birth=preload("res://scripts/rewards/disposable_v3_creation.gd")
const Store=preload("res://scripts/rewards/minimal_v3_windows_storage.gd")
var failures:Array[String]=[]
var assertions:=0
func check(ok:bool,label:String):
	assertions+=1
	if not ok:failures.append(label)
func approve(q:Dictionary)->Dictionary:return {"confirmed":true,"binding":Store.V3.V6.digest(q)}
func run()->Array[String]:
	if not String(ProjectSettings.get_setting("application/config/name")).begins_with("Arena46N-Isolated-"):return ["Refuse non-isolated application"]
	var a:=Birth.prepare("normal",1);var b:=Birth.prepare("normal",1)
	var body:Dictionary=Store.V3.decode(a.text,a.source,"prod_vaelis_thorn","normal").snapshot.copy()
	var root:=CharacterSaveStorage.compact_root().path_join("normal").path_join(String(body.epoch).sha256_text())
	var exe:=ProjectSettings.globalize_path("res://native/windows/safe_head_replace.exe")
	var hash:=FileAccess.get_sha256(exe)
	check(not Store.new(root,a.source,"prod_vaelis_thorn","normal",exe,"0".repeat(64)).valid(),"Wrong packaged helper hash rejected")
	check(not Store.new(root,a.source,"prod_vaelis_thorn","normal",exe+"missing",hash).valid(),"Missing helper rejected")
	var c:=CharacterPersistenceCoordinator.new(null)
	check(c.admit_minimal_snapshot_v3(a.text,a.source,"prod_vaelis_thorn","normal",root).success,"Production-shaped instance admission")
	check(c.attach_minimal_windows(root,exe,hash).success,"Packaged native transport attached")
	var result:=c.publish_minimal_windows()
	check(result.success and result.get("durable",false),"First publication independently read back")
	if not result.success:print(result);c.close_minimal_prototype();return failures
	var route:RefCounted=c._minimal_owner._windows_route
	var loaded:Dictionary=route.load_current()
	check(loaded.success and loaded.text==a.text,"Acknowledged exact bytes")
	check(route._data_names().size()==2,"Only latest current and exact replica")
	var lease:Dictionary=route.acquire()
	var competitor:=Store.new(root,a.source,"prod_vaelis_thorn","normal",exe,hash)
	check(lease.success and not competitor.acquire().success,"Competing native owner excluded")
	if lease.success:
		check(not route.publish(b.text,loaded.head_text,lease.owner).success,"Wrong epoch rejected by publication boundary")
		route.release(lease.owner)
	check(route.load_current().text==a.text,"Wrong epoch never overwrites A")
	var next:=c.prepare_minimal_new_run(1,approve)
	check(next.success,"Real source-authorized NEW RUN creates candidate")
	var pending:String=c.minimal_view().pending_text
	var stale_lease:Dictionary=route.acquire()
	if stale_lease.success:
		check(route.publish(pending,"stale_expected_head",stale_lease.owner).get("reason")=="stale_expected_head","Stale native writer cannot overwrite current head")
		route.release(stale_lease.owner)
	route.fault="disk_full_current.pending"
	var failed:=c.publish_minimal_windows()
	check(not failed.success and c.minimal_view().pending_text==pending,"Interrupted write retains immutable pending bytes")
	check(route.load_current().text==a.text,"Interrupted write preserves acknowledged head")
	route.fault=""
	var retry:=c.publish_minimal_windows()
	check(retry.success and retry.durable,"Exact retry verifies new generation")
	check(route.load_current().text==pending,"Original pending bytes published exactly")
	var before:Dictionary=c._minimal_owner._session.get_state_snapshot()
	check(c.publish_minimal_windows().success and c._minimal_owner._session.get_state_snapshot()==before,"Repeat acknowledgement does not replay source effects")
	loaded=route.load_current()
	var damaged:=FileAccess.open(root.path_join("current_"+String(loaded.head.record_sha256)+".json"),FileAccess.WRITE);damaged.store_string("damaged disposable current");damaged.close()
	check(route.load_current().repair_current,"Exact matching latest replica selected")
	check(route.recover().success and route.load_current().text==pending,"Repair reconstructs exact acknowledged state")
	var head:=FileAccess.open(root.path_join("head.bin"),FileAccess.WRITE);head.store_string("damaged disposable authority");head.close()
	check(not route.load_current().success,"Damaged authority fails closed despite old/temp files")
	c.close_minimal_prototype()
	print("46N_WINDOWS_ROUTE ",assertions," assertions; ",failures)
	return failures
