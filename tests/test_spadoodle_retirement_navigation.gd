extends RefCounted
var assertions:=0
var failures:Array[String]=[]
func check(ok:bool,label:String)->void:
 assertions+=1
 if not ok:failures.append(label)
func corridor()->ArenaCombatSession:
 var s:=ArenaCombatSession.new(2,null,PrimeV3VerticalSliceFixture.ENCOUNTER_WAVE_TWO_SPADOODLES)
 s.configure_battlefield(ArenaBattlefield.new(Rect2i(2000000,2000000,2000000,14000000),[],500000,true))
 check(s.initialize_wave_two_spadoodles(Vector2i(3000000,4000000),Vector2i(3000000,10000000),true).success,"Two real Spadoodles initialize in a legal bounded corridor")
 s.set_opponent_behavior_enabled(false)
 var ids:=s.get_targetable_enemy_ids()
 check(ids.size()==2,"Seed 2 supplies two independent enemies")
 s.simulation.apply_authoritative_position(StringName(ids[1]),Vector2i(3000000,7000000),0)
 return s
func run()->Array[String]:
 var s:=corridor();var ids:=s.get_targetable_enemy_ids();var mover:=StringName(ids[0]);var blocker:=StringName(ids[1])
 var failed:=s._ensure_current_goblin_path(mover)
 check(not failed.success,"Living blocker genuinely closes corridor")
 s.get_actor_state(blocker).current_hpc=0
 var open:=s._ensure_current_goblin_path(mover)
 check(open.success,"Defeating blocker immediately invalidates failed-path backoff within same round: "+str(open))
 check(not s._actor_occupancy().has(String(blocker)),"Defeated actor excluded from planar occupancy")
 check(not s._actor_spatial_occupancy().has(String(blocker)),"Defeated actor excluded from spatial occupancy")
 check(s.request_player_movement(Vector2i(3000000,7000000),10).get("position_microfeet")==Vector2i(3000000,7000000),"Player walks onto defeated Spadoodle position")
 var before:=s.simulation.get_state_snapshot()
 check(not s.simulation.apply_authoritative_position(blocker,Vector2i(3000000,8000000),0).success,"Defeated actor cannot move")
 check(s.simulation.get_state_snapshot()==before,"Rejected defeated movement leaves events, revisions and RNG unchanged")
 var retired:=corridor();var rid:=StringName(retired.get_targetable_enemy_ids()[1]);retired.simulation.retire_wave_combatants(PackedStringArray([rid]))
 check(not retired._actor_occupancy().has(String(rid)),"Retired positive-HPC history excluded from planar occupancy")
 check(not retired._actor_spatial_occupancy().has(String(rid)),"Retired positive-HPC history excluded from spatial occupancy")
 check(not retired._actor_planar_occupancy_at_elevation(&"player",0).has(String(rid)),"Retired history excluded from player collision")
 check(retired.request_player_movement(Vector2i(3000000,7000000),10).get("position_microfeet")==Vector2i(3000000,7000000),"Player crosses retired actor position")
 check(retired.simulation.get_actor_state(rid)!=null,"Historical actor remains available")
 # Reservations from retained non-live actors must not claim an attack slot.
 var key:=String(rid)
 retired._goblin_attack_destinations[key]=Vector2i(3000000,7000000)
 retired._goblin_staging[key]={"destination":Vector2i(3000000,8000000)}
 var occ:=retired._actor_occupancy_with_goblin_reservations(&"player",Vector2i(3000000,4000000))
 check(not occ.has("goblin_attack_reservation:"+key) and not occ.has("staging_reservation:"+key),"Retired staging/attack reservations do not obstruct")
 var snap:=retired.simulation.get_state_snapshot()
 check(not retired.simulation.apply_authoritative_spatial_position(rid,Vector2i(3000000,8000000),0,0).success,"Retired spatial movement rejected")
 check(retired.simulation.get_state_snapshot()==snap,"Retired rejection cannot change history or RNG")
 check(not retired.select_target(rid).success,"Retired actor cannot be selected")
 check(not s.select_target(blocker).success,"Defeated actor cannot be selected")
 check(not s._request_actor_attack(blocker,&"player","47a_dead").success,"Defeated actor cannot attack")
 var live:=corridor()
 var stopped:=live.request_player_movement(Vector2i(3000000,7000000),10)
 check(stopped.get("position_microfeet")!=Vector2i(3000000,7000000),"Living-versus-living collision remains blocking")
 # Independent deterministic re-execution of the released-blocker scenario.
 var peers:Array[ArenaCombatSession]=[]
 for index in range(2):
  var peer:=corridor();var roster:=peer.get_targetable_enemy_ids()
  peer._ensure_current_goblin_path(StringName(roster[0]))
  peer.get_actor_state(StringName(roster[1])).current_hpc=0
  peer.set_opponent_behavior_enabled(true)
  for tick in range(100):peer.advance_by(100000)
  peers.append(peer)
  check(peer.get_resolved_events().any(func(e):return e.event_type==&"physical_attack_declared" and e.source_actor_id==StringName(roster[0])),"Last remaining Spadoodle pursues and attacks after blocker release")
 check(peers[0].get_state_snapshot()==peers[1].get_state_snapshot(),"Released-route deterministic state/RNG equality")
 var events:Array=[]
 for peer in peers:
  var rows:Array=[]
  for event in peer.get_resolved_events():rows.append(event.to_dictionary())
  events.append(rows)
 check(events[0]==events[1],"Released-route exact event-history replay equality")
 _moving_wall_pursuit()
 print("47A ",assertions," assertions; ",failures)
 return failures

func _moving_wall_pursuit()->void:
 var session:ArenaCombatSession
 for seed_value in range(1,17):
  var candidate:=ArenaCombatSession.new(seed_value,null,PrimeV3VerticalSliceFixture.ENCOUNTER_WAVE_TWO_SPADOODLES)
  candidate.configure_battlefield(ArenaBattlefield.create_task16_test_arena())
  var init:=candidate.initialize_wave_two_spadoodles(Vector2i(20000000,12000000),Vector2i(34000000,12000000),true)
  if init.success and candidate.get_targetable_enemy_ids().size()==3:session=candidate;break
 check(session!=null,"Genuine d3 fixture supplies maximum three Spadoodles")
 if session==null:return
 session.get_actor_state(&"player").current_hpc=100000 # Disposable survival fixture, not a rule change.
 var ids:=session.get_targetable_enemy_ids();var origins:Dictionary={}
 for id in ids:origins[id]=session.get_actor_state(StringName(id)).position_microfeet
 session.set_opponent_behavior_enabled(true)
 var legal:=true
 for tick in range(700):
  if tick==60:session.simulation.apply_authoritative_position(&"player",Vector2i(20000000,15000000),0)
  session.advance_by(100000)
  for id in session.get_targetable_enemy_ids():
   var state:=session.get_actor_state(StringName(id))
   legal=legal and session._battlefield.is_position_legal(StringName(id),state.position_microfeet,session._actor_occupancy()).legal
 check(legal,"Three-Spadoodle moving-target wall pursuit retains living collision separation")
 check(Array(ids).all(func(id):return session.get_actor_state(StringName(id)).position_microfeet!=origins[id]),"Every Spadoodle advances around the wall rather than remaining at spawn")
 check(session.get_resolved_events().any(func(e):return e.event_type==&"physical_attack_declared" and ids.has(String(e.source_actor_id))),"Moving-target wall pursuit reaches original claw attacks")
