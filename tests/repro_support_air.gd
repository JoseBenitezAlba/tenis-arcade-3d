extends SceneTree
# Caso minimo: contactos con la suela en el aire (modelo real). Traza cadera, pies y apoyo por fotograma.
func _initialize():call_deferred("run")
func run():
 var host=load("res://scripts/main.gd").new();host._register_inputs()
 for c in [[72,1238,0],[42117,1326,1]]:
  var test_seed:int=c[0];var target:int=c[1];var actor:int=c[2]
  seed(test_seed)
  var mv=MatchView.new();mv.set_meta("surface","clay");mv.setup({"demo":true,"surface":"clay","AIP":host.DIFF_PARAMS[1],"sets_to_win":1});root.add_child(mv);mv.set_physics_process(false);await process_frame;seed(test_seed)
  for frame in target+1:
   mv._physics_process(1.0/60.0)
   if frame<target-6:continue
   var f=mv.rigs[actor];var e=mv.sim.pl[actor]
   var out:String="REPRO seed=%d frame=%d state=%s kind=%s swing=%.2f w=%.2f"%[test_seed,frame,f.state,e.kind,e.swing,f.tennis_contact_weight]
   var hip:int=f.skel.find_bone("UpperLeg_L")
   out+=" hipY=%.3f pos.y=%.3f sup_age=%.2f sup_foot=%d"%[(f.skel.global_transform*f._current_global_pose(hip).origin).y,f.position.y,f._support_age,f._support_foot]
   for side in ["L","R"]:
    var foot:int=f.skel.find_bone("Foot_"+side);var fp:Transform3D=f.skel.global_transform*f._current_global_pose(foot);var sole:float=INF
    for p in f._foot_points.get(foot,[]):sole=minf(sole,(fp*p).y)
    out+=" sole%s=%.3f"%[side,sole]
   print(out)
  mv.queue_free()
 quit()
