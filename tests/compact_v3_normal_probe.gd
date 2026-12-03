extends "res://tests/disposable_v3_playable_probe.gd"
class InitialWriteFailure extends "res://scripts/ui/compact_v3_character_selection.gd":
	var fail_initial_write:=false
	func _adopt_test_runtime()->void:
		super._adopt_test_runtime()
		if fail_initial_write and not OS.has_feature("web"):
			_owner._minimal_owner._windows_route.fault="disk_full_current.pending"
var desired_epoch:=""
var boost_next_creation:=false
func open_scene(mode:String,create:bool)->void:
	scene=load("res://scenes/test_arena.tscn").instantiate();controller=scene.get_node("CombatController");controller.combat_seed=1
	if not OS.has_feature("web"):
		var exported:Dictionary={}
		for property:Dictionary in controller.get_property_list():
			if String(property.name).ends_with("_path") or property.name=="combat_seed":exported[property.name]=controller.get(property.name)
		controller.set_script(InitialWriteFailure)
		for key:String in exported:controller.set(key,exported[key])
	get_tree().root.add_child(scene);await get_tree().process_frame
	controller.set_physics_process(false);controller._player.set_physics_process(false)
	for i in range(500):
		if not controller._catalog_pending:break
		controller._poll_browser_persistence();await get_tree().create_timer(0.01).timeout
	if not create:
		var found:=false
		for i in range(controller._rows.size()):
			if controller._rows[i].descriptor.get("epoch")==desired_epoch:controller._list.select(i);found=true;break
		check(found,"LOAD lists the exact previously selected character")
	if create and boost_next_creation:await pointer(controller._dev_tools_button)
	await pointer(controller._buttons.Create if create else controller._buttons.Load)
	if create:
		check(controller._creation_dialog.visible,"NEW CHARACTER requires explicit independent-instance confirmation")
		if boost_next_creation:
			check(controller._creation_boost.visible,"XP choice is offered only through visible DEV tools")
			controller._creation_boost.grab_focus()
			for down:bool in [true,false]:
				var space:=InputEventKey.new();space.window_id=controller._creation_boost.get_window().get_window_id();space.keycode=KEY_SPACE;space.physical_keycode=KEY_SPACE;space.pressed=down;controller._creation_boost.get_viewport().push_input(space,true)
			await get_tree().process_frame
			check(controller._creation_boost.button_pressed,"Actual dialog keyboard control selects XP ×10")
			boost_next_creation=false
		var confirm:Button=controller._creation_dialog.get_ok_button();confirm.grab_focus()
		for down:bool in [true,false]:
			var key:=InputEventKey.new();key.window_id=confirm.get_window().get_window_id();key.keycode=KEY_ENTER;key.physical_keycode=KEY_ENTER;key.pressed=down;confirm.get_viewport().push_input(key,true)
		await get_tree().process_frame
	await wait_saved()
	if controller._owner==null:check(false,"NORMAL admission did not create owner");return
	controller._player.set_physics_process(false)
	check(controller._selected.epoch==body().epoch,"Selected epoch bound before runtime admission")
	check(controller._player==controller._owner._minimal_owner._player,"Real NORMAL scene player bound to existing coordinator")
	check(controller._portable.text=="Portable backups unavailable for compact v3","Truthful unsupported portable backup state")
func close_scene()->void:
	if controller!=null and controller._owner!=null:desired_epoch=body().epoch
	await super.close_scene()
func run()->Dictionary:
	await exercise("normal")
	if not failures.is_empty():return {"success":false,"assertions":assertions,"failures":failures}
	var epoch_a:=desired_epoch
	await open_scene("normal",false)
	await defeat_wave()
	for wave in [2,3,4,5]:
		controller._combat_inventory_open=false;controller._update_rewards_panel(true)
		await pointer(controller._encounter_button);await wait_saved();await defeat_wave()
	controller._combat_inventory_open=false;controller._update_rewards_panel(true)
	await pointer(controller._encounter_button);await wait_saved()
	check(controller._session.get_encounter_state()==ArenaCombatSession.ENCOUNTER_PLAYER_VICTORY,"Genuine completed circuit reaches original victory")
	var completed:=body()
	await pointer(controller._buttons.NewRun)
	check(controller._new_dialog.visible,"Completed-circuit NEW RUN still requires confirmation")
	var confirm:Button=controller._new_dialog.get_ok_button();confirm.grab_focus()
	for down:bool in [true,false]:
		var key:=InputEventKey.new();key.window_id=confirm.get_window().get_window_id();key.keycode=KEY_ENTER;key.physical_keycode=KEY_ENTER;key.pressed=down;confirm.get_viewport().push_input(key,true)
	await get_tree().process_frame;await wait_saved()
	controller._player.set_physics_process(false)
	check(body().epoch==completed.epoch and body().evidence==completed.evidence and body().current.run_history.size()==completed.current.run_history.size()+1,"Completed NEW RUN retains all source-earned permanent evidence")
	var a:=body();await close_scene()
	await open_scene("normal",true)
	var b:=body();var epoch_b:String=b.epoch
	check(epoch_a!=epoch_b,"Two genuine NORMAL instances have distinct immutable epochs")
	check(b.evidence.awards.is_empty() and b.evidence.item_debits.is_empty() and b.current.xp.earned==0,"B did not inherit A rewards or consumption")
	await close_scene();desired_epoch=epoch_a;await open_scene("normal",false)
	check(body()==a,"Restart/list/resume A preserves every acknowledged field independently of B")
	await close_scene();desired_epoch=epoch_b;await open_scene("normal",false)
	check(body()==b,"Restart/list/resume B preserves every acknowledged field independently of A")
	if OS.has_feature("web"):
		for i in range(controller._rows.size()):
			if controller._rows[i].descriptor.get("epoch")==epoch_a:controller._list.select(i);break
		await pointer(controller._buttons.Load)
		check(controller._opening=="read","Character switching is genuinely asynchronous")
		await pointer(controller._cancel)
		for i in range(1000):
			controller._poll_browser_persistence()
			if controller._opening.is_empty():break
			await get_tree().create_timer(0.01).timeout
		check(controller._selected.epoch==epoch_b and body()==b,"Cancel retains B and cannot admit a late A callback")
		check(controller._failed.is_empty(),"Canceled read is not displayed as a saved/failed mutation")
	await close_scene();boost_next_creation=true;await open_scene("normal",true)
	check(controller._selected.namespace=="normal" and controller._session.get_run_reward_policy().xp_multiplier==10,"DEV XP ×10 does not create a DEV profile")
	check(not controller._developer_refresh_button.visible,"NORMAL ×10 does not authorize DEV Refresh")
	await defeat_wave()
	for wave in [2,3,4]:
		controller._combat_inventory_open=false;controller._update_rewards_panel(true)
		await pointer(controller._encounter_button);await wait_saved();await defeat_wave()
	for button:Button in controller._rewards_panel.find_children("*","Button",true,false):
		if button.text=="CHARACTER ADVANCEMENT" and not button.button_pressed:await pointer(button)
	for i in range(controller._advancement_options.size()):
		if controller._advancement_options[i].get("target_id")=="end":controller._advancement_option.select(i);break
	controller._on_advancement_option_selected(controller._advancement_option.selected)
	var earned_before:Dictionary=body().current.xp.duplicate(true)
	check(not controller._purchase_advancement_button.disabled,"Actual source rewards afford END; no fabricated EXPC")
	await pointer(controller._purchase_advancement_button);await wait_saved()
	check(body().evidence.purchases.size()==1 and body().current.xp.earned==earned_before.earned and body().current.xp.spent==earned_before.spent+3000,"Actual END purchase spends EXPC exactly once without altering EXPM")
	var purchased:=body()
	for i in range(controller._rows.size()):
		if controller._rows[i].descriptor.get("epoch")==epoch_b:controller._list.select(i);break
	if not controller._panel.visible:await pointer(controller._tools_toggle)
	await pointer(controller._buttons.Save);await wait_saved()
	check(controller._selected.epoch==purchased.epoch and body().epoch==purchased.epoch,"Selecting a different list row never retargets SAVE")
	purchased=body();await close_scene();await open_scene("normal",false)
	check(body()==purchased,"Purchased END/progression survive cold admission independently")
	check(not controller._session.request_developer_character_refresh("normal_x10_rejected").success,"NORMAL ×10 cannot Refresh in downtime")
	var awarded:=body();var v3=preload("res://scripts/rewards/minimal_character_snapshot_v3.gd");var projection:Dictionary=v3.projection(awarded);var policies:Dictionary=v3._multipliers(projection)
	check(awarded.current.xp.earned>0 and not awarded.evidence.awards.is_empty() and awarded.evidence.awards.all(func(award):
		var verified:Dictionary=CharacterProfileProjection.validate_playable_xp_award(projection,award,policies)
		return verified.success and policies[verified.run_id]==10),"Original source awards use the admitted ×10 policy")
	await close_scene();desired_epoch=epoch_b;await open_scene("normal",false)
	check(body()==b and controller._session.get_run_reward_policy().xp_multiplier==1,"Other instance policy/rewards remain independent of boosted character")
	if not OS.has_feature("web"):
		controller.fail_initial_write=true
		await pointer(controller._buttons.Create)
		var initial_confirm:Button=controller._creation_dialog.get_ok_button();initial_confirm.grab_focus()
		for down:bool in [true,false]:
			var enter:=InputEventKey.new();enter.window_id=initial_confirm.get_window().get_window_id();enter.keycode=KEY_ENTER;enter.physical_keycode=KEY_ENTER;enter.pressed=down;initial_confirm.get_viewport().push_input(enter,true)
		await get_tree().process_frame
		check(not controller._failed.is_empty() and "NOT SAVED" in controller._status.text,"Initial publication failure is truthful and blocked")
		var failed_birth:Dictionary=body()
		check(failed_birth.epoch!=epoch_b and failed_birth.sequence==1 and not controller._verified and is_instance_valid(controller._player),"Initial failure retains the unacknowledged new character and live actor")
		controller.fail_initial_write=false;controller._owner._minimal_owner._windows_route.fault=""
		await pointer(controller._buttons.Retry);await wait_saved()
		check(body()==failed_birth and controller._verified,"Initial retry durably acknowledges exactly the same source character")
		for i in range(controller._rows.size()):
			if controller._rows[i].descriptor.get("epoch")==epoch_b:controller._list.select(i);break
		await pointer(controller._buttons.Load);await wait_saved()
		check(body()==b,"Failed/retried creation cannot overwrite previous acknowledged B")
	if not controller._panel.visible:await pointer(controller._tools_toggle)
	check(controller._panel.visible and Rect2(Vector2.ZERO,get_viewport().get_visible_rect().size).encloses(controller._panel.get_global_rect()),"NORMAL character/save panel fits the actual viewport")
	if not OS.has_feature("web") and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0]+".png")
	return {"success":failures.is_empty(),"assertions":assertions,"failures":failures,"measures":measures}
