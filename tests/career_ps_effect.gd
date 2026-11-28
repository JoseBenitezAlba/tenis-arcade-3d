extends SceneTree
# player_from_stats con energía/forma extremas: valores acotados y un partido simulado sin errores ni NaN.
func _initialize():call_deferred('run')
func run():
	var host=load('res://scripts/main.gd').new();host._register_inputs()
	var c:=Career.new();c.new_career('PS')
	var rows=[[100.0,50.0],[100.0,100.0],[100.0,0.0],[50.0,50.0],[0.0,0.0],[0.0,100.0]]
	for r in rows:
		c.data.energy=r[0];c.data.form=r[1]
		var p=c.player_from_stats()
		print('PS energia=',r[0],' forma=',r[1],' speed=',snappedf(p.speed,0.01),' T=',snappedf(p.T,0.001),' err=',snappedf(p.err,0.001))
		assert(p.speed>4.5 and p.speed<9.0 and p.T>0.8 and p.T<1.5 and p.err>0.9 and p.err<2.2)
	for r in [[100.0,50.0],[0.0,0.0]]:
		c.data.energy=r[0];c.data.form=r[1]
		seed(777)
		var mv=MatchView.new();mv.set_meta('surface','hard')
		mv.setup({'demo':false,'surface':'hard','AIP':host.DIFF_PARAMS[1],'PS':c.player_from_stats(),'sets_to_win':1,'career':true})
		root.add_child(mv);await process_frame;mv.set_physics_process(false)
		for i in 4000:mv._physics_process(1.0/60)
		var s=mv.sim
		print('SIM energia=',r[0],' estado=',s.state,' juegos=',s.M.sets if 'M' in s else '?')
		assert(not is_nan(s.pl[0].x) and not is_nan(s.pl[0].z))
		mv.queue_free();await process_frame
	print('PASS PS acotado y simulación estable')
	Career.delete_save();quit(0)
