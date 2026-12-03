extends RefCounted
const Birth=preload("res://scripts/rewards/disposable_v3_creation.gd")
const V3=preload("res://scripts/rewards/minimal_character_snapshot_v3.gd")
var failures:Array[String]=[]
var assertions:=0
func check(ok:bool,label:String):
	assertions+=1
	if not ok:failures.append(label)
func approve(q:Dictionary)->Dictionary:return {"confirmed":true,"binding":V3.V6.digest(q)}
func run()->Array[String]:
	var a:=Birth.prepare("normal",1);var b:=Birth.prepare("normal",1)
	var boosted:=Birth.prepare("normal",1,10)
	check(boosted.success,"Original NORMAL explicit ×10 admission policy remains supported")
	if boosted.success:
		var boosted_body:Dictionary=V3.decode(boosted.text,boosted.source,"prod_vaelis_thorn","normal").snapshot.copy()
		check(boosted_body.current.recovery.ledger.xp_multiplier==10 and boosted_body.current.xp.earned==0,"New run captures ×10 without retroactive XP")
	check(a.success and b.success,"Two source-authorized fresh creations")
	if not a.success or not b.success:return failures
	var ca:Dictionary=V3.decode(a.text,a.source,"prod_vaelis_thorn","normal").snapshot.copy()
	var cb:Dictionary=V3.decode(b.text,b.source,"prod_vaelis_thorn","normal").snapshot.copy()
	check(ca.epoch!=cb.epoch,"Fresh immutable instance epochs differ")
	check(ca.current.character_id==cb.current.character_id,"Verified authored profile binding unchanged")
	var roots:=[CharacterSaveStorage.compact_root().path_join("normal").path_join(String(ca.epoch).sha256_text()),CharacterSaveStorage.compact_root().path_join("normal").path_join(String(cb.epoch).sha256_text())]
	var owner:=CharacterPersistenceCoordinator.new(null)
	var result:=owner.admit_minimal_snapshot_v3(a.text,a.source,"prod_vaelis_thorn","normal",roots[0])
	check(result.success,"A binds exact production instance root: "+str(result))
	if not result.success:
		print(failures);return failures
	check(owner._minimal_owner._service.storage._root==roots[0],"Service root retained")
	var swapped:=CharacterPersistenceCoordinator.new(null)
	check(not swapped.admit_minimal_snapshot_v3(b.text,b.source,"prod_vaelis_thorn","normal",roots[0]).success,"Valid B cannot be substituted into A")
	var second:=CharacterPersistenceCoordinator.new(null)
	check(second.admit_minimal_snapshot_v3(b.text,b.source,"prod_vaelis_thorn","normal",roots[1]).success,"B independently binds its root")
	check(not CharacterPersistenceCoordinator.new(null).admit_minimal_snapshot_v3(a.text,a.source,"prod_vaelis_thorn","dev_normal",roots[0]).success,"Wrong namespace rejected")
	var next:=owner.prepare_minimal_new_run(1,approve)
	check(next.success,"Original confirmed NEW RUN supported")
	check(owner._minimal_owner._service.storage._root==roots[0],"NEW RUN never changes root or selects legacy")
	check(owner._minimal_owner._current.copy().epoch==ca.epoch,"NEW RUN retains epoch")
	check(second.minimal_view().body_json==JSON.stringify(cb,"",true,true),"B current state unchanged by A NEW RUN")
	owner.close_minimal_prototype();second.close_minimal_prototype()
	print("46N_INSTANCE_ADMISSION ",assertions," assertions; ",failures)
	return failures
