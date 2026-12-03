extends RefCounted
var assertions:=0
var failures:Array[String]=[]
func check(ok:bool,label:String):
	assertions+=1
	if not ok:failures.append(label)
func run()->Array[String]:
	var root:=CharacterSaveStorage.compact_root().path_join("normal/"+"a".repeat(64))
	check(CharacterSaveStorage.new()._root==CharacterSaveStorage.DEFAULT_ROOT,"Legacy default unchanged (construction only)")
	check(CharacterSaveStorage.new(root)._root.is_empty(),"Legacy constructor still rejects production override")
	var guard:=CharacterSaveStorage.compact_writer_guard(root)
	check(guard._root==root,"Exact production compact root retained")
	for bad:String in ["",root+"/../other",root+"/extra",CharacterSaveStorage.DEFAULT_ROOT,root.replace("/normal/","/test/"),root.replace("a".repeat(64),"z".repeat(64))]:
		var rejected:=CharacterSaveStorage.compact_writer_guard(bad)
		check(rejected._root.is_empty() and not rejected.get_storage_status().success,"Reject compact root: "+bad)
		check(CharacterSaveStorage.compact_writer_guard(rejected._root)._root.is_empty(),"Invalid reopen never selects legacy root")
	var test_root:=OS.get_cache_dir().path_join("itank-storage-tests/46n_constructor_only")
	check(CharacterSaveStorage.new(test_root)._root==test_root,"Existing test-root rule unchanged")
	var lease:=guard.acquire_writer("prod_vaelis_thorn")
	check(lease.success,"Exclusive writer acquired in isolated app root")
	if lease.success:
		var reopened:=CharacterSaveStorage.compact_writer_guard(guard._root)
		check(reopened._root==root,"Reopening retains selected compact root")
		check(not reopened.acquire_writer("prod_vaelis_thorn").success,"Competing writer rejected")
		check(guard.release_writer("prod_vaelis_thorn",lease.owner).success,"Original owner releases")
		var next:=reopened.acquire_writer("prod_vaelis_thorn")
		check(next.success,"Writer recovered after release")
		if next.success:reopened.release_writer("prod_vaelis_thorn",next.owner)
	print("46N_WRITER_GUARD ",assertions," assertions; ",failures)
	return failures
