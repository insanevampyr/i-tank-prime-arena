extends "res://scripts/ui/disposable_v3_arena.gd"
const Catalog=preload("res://scripts/rewards/compact_v3_character_catalog.gd")
var _selected:Dictionary={}
var _fresh:Dictionary={}
var _rows:Array=[]
var _list:OptionButton
var _catalog_pending:=false
var _catalog_ticket:=""
var _prior:Dictionary={}
var _compact_instructions:Label
var _portable:Label
var _attempt:Dictionary={}
var _selection_retry:=false
var _selection_cancel:=false
var _cancel:Button
var _creation_dialog:ConfirmationDialog
var _creation_boost:Button
var _creation_confirmed:=false
func _requested_slot()->String:return "normal-selection"
func _allow_route(_value:String)->bool:return true
func _ready()->void:
	super._ready()
	_panel.get_child(0).get_child(0).text="CHARACTER SELECTION · Vaelis Thorn preset"
	_tools_toggle.text="CHARACTERS / SAVE"
	_buttons.Create.text="NEW CHARACTER";_buttons.Load.text="LOAD / RESUME RUN"
	_new_dialog.title="Start a new run?"
	_mode_option.hide() # New characters use NORMAL; DEV overlay does not choose a namespace.
	_list=OptionButton.new();_list.name="CompactCharacterList";_list.focus_mode=Control.FOCUS_NONE;_list.fit_to_longest_item=false;_list.clip_text=true;_list.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	_panel.get_child(0).add_child(_list)
	var refresh:=Button.new();refresh.text="REFRESH CHARACTER LIST";refresh.focus_mode=Control.FOCUS_NONE;refresh.pressed.connect(_refresh_catalog)
	_panel.get_child(0).add_child(refresh)
	_portable=Label.new();_portable.text="Portable backups unavailable for compact v3";_portable.add_theme_font_size_override("font_size",12);_portable.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_panel.get_child(0).add_child(_portable)
	var legacy:=Button.new();legacy.text="LEGACY CHARACTERS / TEST FIXTURES";legacy.focus_mode=Control.FOCUS_NONE
	legacy.pressed.connect(func():
		if _safe_switch():get_tree().change_scene_to_file("res://scenes/legacy_arena.tscn"))
	_panel.get_child(0).add_child(legacy)
	_panel.offset_top=-390
	var title:=_character_selector.get_parent().get_node_or_null("Title")
	if title!=null:title.text="ITank Prime Arena"
	var instructions:=_character_selector.get_parent().get_node_or_null("Instructions")
	if instructions!=null:_compact_instructions=instructions;instructions.text="WASD moves | Click / Space attacks | CHARACTER MENU: inventory | CHARACTERS / SAVE: checkpoints"
	_cancel=Button.new();_cancel.text="CANCEL CHARACTER LOAD";_cancel.focus_mode=Control.FOCUS_NONE
	_cancel.pressed.connect(_cancel_character_load)
	_panel.get_child(0).add_child(_cancel)
	_panel.offset_top=-430
	_creation_dialog=ConfirmationDialog.new();_creation_dialog.title="Create a new Vaelis Thorn?";_creation_dialog.dialog_text="New independent character from the verified Vaelis preset. Existing characters are preserved."
	_creation_dialog.get_label().autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_creation_boost=_creation_dialog.add_button("XP ×10: OFF",false,"xp");_creation_boost.toggle_mode=true
	_creation_boost.toggled.connect(func(value:bool):_next_run_xp_boost=value;_creation_boost.text="XP ×10: ON" if value else "XP ×10: OFF";_update_xp_multiplier_control())
	_creation_dialog.min_size=Vector2i(720,150)
	_creation_dialog.confirmed.connect(func():_creation_confirmed=true;_open_test(true))
	add_child(_creation_dialog)
	_refresh_catalog()
func _set_test_tools(open:bool)->void:
	super._set_test_tools(open)
	_tools_toggle.text="CLOSE CHARACTERS" if open else "CHARACTERS / SAVE"
func _can_select_next_run_xp()->bool:
	if _owner==null:return _opening.is_empty() and _failed.is_empty()
	return super._can_select_next_run_xp()
func _can_begin_test_new_run()->bool:
	return super._can_begin_test_new_run() or (_owner!=null and _session.get_encounter_state()==Session.ENCOUNTER_PLAYER_VICTORY and _owner._minimal_owner._service.recovery.get("phase")=="complete")
func _next_test_run_multiplier()->int:
	if _mode=="dev_normal":return super._next_test_run_multiplier()
	if _session.get_encounter_state()==Session.ENCOUNTER_PLAYER_VICTORY:return 10 if _next_run_xp_boost else 1
	return int(_session.get_run_reward_policy().xp_multiplier)
func _attack_input_is_blocked_by_ui()->bool:
	return (_creation_dialog!=null and _creation_dialog.visible) or super._attack_input_is_blocked_by_ui()
func _reset_encounter()->void:
	_last_ui_message="Use confirmed NEW RUN from an acknowledged checkpoint; compact characters are never reset implicitly."
func _safe_switch()->bool:
	return _opening.is_empty() and (_owner==null or (_failed.is_empty() and _owner._minimal_owner._pending.is_empty() and _owner._minimal_owner._browser_phase.is_empty() and _session.get_encounter_state() in [Session.ENCOUNTER_READY,Session.ENCOUNTER_BETWEEN_WAVE_DOWNTIME,Session.ENCOUNTER_PLAYER_VICTORY]))
func _refresh_catalog()->void:
	if not _safe_switch():return
	if OS.has_feature("web"):
		Catalog.cancel_browser(_catalog_ticket);_catalog_ticket=Catalog.begin_browser();_catalog_pending=true
	else:_accept_catalog(Catalog.windows_list())
func _accept_catalog(result:Dictionary)->void:
	_catalog_pending=false;_list.clear();_rows=[]
	if not result.success:_list.add_item("Storage unavailable — retry listing");return
	_rows=result.rows
	for row:Dictionary in _rows:
		_list.add_item(row.label)
		_list.set_item_tooltip(_list.item_count-1,str(row.descriptor))
	if _rows.is_empty():_list.add_item("No compact characters — choose NEW CHARACTER")
func _runtime_root()->String:return Catalog.root(_selected)
func _birth()->Dictionary:return _fresh
func _browser_store(starter:Dictionary)->RefCounted:
	return BrowserStore.new(BrowserStore.production_name(_selected.namespace,_selected.epoch),starter.source,_selected.profile,_selected.namespace)
func _native_store()->RefCounted:
	var starter:=PlayableCharacterAdmission.prepare_starter(&"vaelis_thorn",_selected.namespace)
	var metadata:=FileAccess.get_file_as_string("res://native/windows/helper.json") if FileAccess.file_exists("res://native/windows/helper.json") else "{}"
	var manifest:Variant=JSON.parse_string(metadata)
	if not manifest is Dictionary or manifest.get("app_name")!=ProjectSettings.get_setting("application/config/name"):manifest={}
	return WindowsStore.new(_runtime_root(),starter.source,_selected.profile,_selected.namespace,ProjectSettings.globalize_path("res://native/windows/safe_head_replace.exe"),str(manifest.get("sha256","")))
func _open_test(create:bool)->void:
	if not _safe_switch() or _catalog_pending:return
	if _owner!=null and not _owner._minimal_owner._matched_runtime().success:return
	var target:Dictionary
	if create:
		if not _creation_confirmed:
			_creation_boost.visible=_dev_tools_enabled;_creation_boost.button_pressed=_next_run_xp_boost
			_creation_dialog.popup_centered(Vector2i(720,150));return
		_creation_confirmed=false
		_fresh=Birth.prepare("normal",combat_seed,10 if _creation_boost.button_pressed else 1)
		if not _fresh.success:_test_failure(_fresh);return
		var cold:=V3.decode(_fresh.text,_fresh.source,"prod_vaelis_thorn","normal")
		if not cold.success:_test_failure(cold);return
		target=Catalog.descriptor(cold.snapshot.copy())
	else:
		if _list.selected<0 or _list.selected>=_rows.size():return
		target=_rows[_list.selected].descriptor.duplicate(true)
		target.erase("sequence")
		if target.is_empty():_test_failure({"reason":"selected_character_unavailable"});return
	_attempt={"target":target.duplicate(true),"fresh":_fresh.duplicate(true),"create":create}
	_selection_retry=false;_selection_cancel=false
	_prior={"owner":_owner,"route":_route,"selected":_selected.duplicate(true),"mode":_mode}
	_freeze_browser_motion()
	_owner=null;_route=null;_selected=target.duplicate(true);_mode=target.namespace
	super._open_test(create)
func _complete_test_load(loaded:Dictionary)->void:
	if _selection_cancel:
		_test_failure({"reason":"character_selection_canceled"});_failed="";_attempt={};_selection_retry=false;_selection_cancel=false;_render_test_status();return
	if loaded.get("success",false) and not loaded.get("empty",true):
		var starter:=PlayableCharacterAdmission.prepare_starter(&"vaelis_thorn",_mode)
		if not Catalog.matches(_selected,loaded.text,starter.source):_test_failure({"reason":"selected_instance_epoch_mismatch"});return
	super._complete_test_load(loaded)
	if _owner!=null and _owner!=_prior.get("owner") and _failed.is_empty():
		_next_run_xp_boost=false
		if _prior.get("owner")!=null:_prior.owner.close_minimal_prototype()
		if OS.has_feature("web") and _prior.get("route")!=null:_prior.route.close()
		_prior={}
func _adopt_test_runtime()->void:
	# Admission has succeeded and the new actor is about to replace the old one.
	# A subsequent first-publication failure owns the new pending bytes; it must
	# never restore an already retired actor or retarget retry to the old slot.
	if _prior.get("owner")!=null:_prior.owner.close_minimal_prototype()
	if OS.has_feature("web") and _prior.get("route")!=null:_prior.route.close()
	_prior={}
	super._adopt_test_runtime()
func _test_failure(result:Dictionary)->void:
	if not _prior.is_empty():
		_selection_retry=true
		if OS.has_feature("web") and _route!=null and _route!=_prior.route:_route.close()
		if _owner!=null and _owner!=_prior.owner:_owner.close_minimal_prototype()
		_owner=_prior.owner;_route=_prior.route;_selected=_prior.selected;_mode=_prior.mode;_prior={}
	super._test_failure(result)
func _cancel_character_load()->void:
	if _opening=="read":_selection_cancel=true;return
	if _selection_retry and _opening.is_empty():
		_selection_retry=false;_attempt={};_failed=""
		_last_ui_message="Character load canceled; previous character retained."
		_render_test_status()
func _retry_test()->void:
	if not _selection_retry:super._retry_test();return
	if not _opening.is_empty() or _attempt.is_empty():return
	_failed="";_selection_retry=false;_selection_cancel=false
	_prior={"owner":_owner,"route":_route,"selected":_selected.duplicate(true),"mode":_mode}
	_owner=null;_route=null;_selected=_attempt.target.duplicate(true);_mode=_selected.namespace;_fresh=_attempt.fresh.duplicate(true)
	super._open_test(_attempt.create)
func _poll_browser_persistence()->void:
	if _catalog_pending:
		var result:=Catalog.poll_browser(_catalog_ticket)
		if result.get("state")!="pending":_accept_catalog(result)
	super._poll_browser_persistence()
func _render_test_status()->void:
	super._render_test_status()
	_last_ui_message=_last_ui_message.replace("Disposable ","Compact ").replace("DISPOSABLE ","COMPACT ")
	if _panel==null:return
	if _compact_instructions!=null and "R resets" in _compact_instructions.text:_compact_instructions.text=_compact_instructions.text.replace("R resets","CHARACTERS / SAVE: checkpoints")
	if _cancel!=null:_cancel.disabled=_opening!="read" and not _selection_retry
	if _owner!=null and _session.get_encounter_state()==Session.ENCOUNTER_RUNNING:
		_encounter_button.text="RUN ACTIVE";_encounter_button.disabled=true
	_buttons.Save.disabled=_buttons.Save.disabled or (_owner!=null and _session.get_encounter_state()!=Session.ENCOUNTER_BETWEEN_WAVE_DOWNTIME)
	_buttons.NewRun.disabled=_buttons.NewRun.disabled or not _safe_switch()
	_buttons.Create.disabled=not _safe_switch() or _catalog_pending;_buttons.Load.disabled=not _safe_switch() or _catalog_pending
	if _owner==null and _failed.is_empty() and _opening.is_empty():_status.text="Choose NEW CHARACTER or select a compact character to RESUME RUN. Legacy characters stay separate."
	if _owner!=null and _failed.is_empty() and _opening.is_empty():_status.text="CHECKPOINT VERIFIED · Vaelis Thorn · "+_selected.key.left(10)+" · XP ×"+str(_session.get_run_reward_policy().xp_multiplier)+" LOCKED"

func _exit_tree()->void:
	if OS.has_feature("web"):Catalog.cancel_browser(_catalog_ticket)
	if _prior.get("owner")!=null:_prior.owner.close_minimal_prototype()
	super._exit_tree()
