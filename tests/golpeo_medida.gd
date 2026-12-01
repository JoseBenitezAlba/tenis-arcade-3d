extends SceneTree
# Medicion del golpeo humano: un jugador guionizado devuelve los golpes de la CPU
# pulsando GOLPE a una distancia de la bola y soltando tras distintos tiempos, con
# distintas direcciones. Mide devoluciones, retardo pulsar->contacto y direccion.
func _run(pd:float,hold:int,aim:float)->Dictionary:
	var D=load("res://scripts/main.gd").DIFF_PARAMS[1]
	var pts_xz=[];var outs=0;var misses=[];var land=[];var wait_b=false;var hx=0.0
	var ok=0;var tried=0;var lat=[];var ang=[];var pts=0
	seed(42117)
	var sim=TennisSim.new(false,D,{"speed":7.0,"T":1.0,"err":1.0},"CPU",1)
	var press_f=-1;var rel_f=-1;var f=0
	for i in 60*240:
		var e=sim.pl[0];var b=sim.ball
		sim.inp.x=0.0;sim.inp.y=0.0
		var incoming:bool=sim.state=="play" and b.in_play and b.last==1 and b.vz<0.0
		if incoming:
			sim.inp.x=clampf((b.x-e.x)*2.0,-1.0,1.0)
			var dz:float=b.z-e.z
			if dz<pd and dz>-0.5 and press_f<0 and e.swing<=0.0:
				sim.inp.hit=true;press_f=f;rel_f=f+hold;tried+=1
			elif press_f>=0 and f==rel_f:
				sim.inp.hit_rel=true
			if press_f>=0 and aim!=0.0: sim.inp.x=aim
		if press_f>=0 and b.z<e.z-1.0 and incoming:
			misses.append([snappedf(b.x-e.x,0.1),snappedf(b.y,0.1),snappedf(e.speed,0.1),sim.pl[0].getup_t>0.0,e.cool>0.0])
			press_f=-1
		if not incoming and press_f>=0 and f>rel_f+30: press_f=-1
		if sim.state=="serve" and sim.M.server==0:
			if sim.serve_stage=="ready" and sim.state_t>0.5: sim.inp.hit=true
		sim.update(1.0/60);f+=1
		for ev in sim.events:
			if ev.t=="hit" and ev.id==0 and press_f>=0:
				ok+=1;lat.append(f-press_f)
				wait_b=true;hx=sim.ball.x
				press_f=-1
			if ev.t=="bounce" and wait_b and sim.ball.z>sim.NZ:
				land.append(sim.ball.x);wait_b=false;pts_xz.append([snappedf(sim.ball.x,0.01),snappedf(sim.ball.z,0.01)])
				if absf(sim.ball.x)>4.115 or sim.ball.z>sim.L: outs+=1
			if ev.t=="point": pts+=1
		sim.events.clear()
	var la=0.0;var aa=0.0
	for x in lat: la+=x
	for x in ang: aa+=x
	var n=maxf(lat.size(),1)
	var lx=0.0
	for x in land: lx+=x
	return {"pts":pts,"tried":tried,"ok":ok,"lat":la/n,"ang":lx/maxf(land.size(),1),"nland":land.size(),"miss":misses,"outs":outs,"xz":pts_xz}
func _initialize():
	for hold in [2,8,18]:
		var r=_run(3.5,hold,0.0)
		print("LATENCIA hold_f=",hold," pulsaciones=",r.tried," golpes=",r.ok," pulsar_a_contacto_medio_f=",snappedf(r.lat,0.1))
	print('FALLOS (dx_bola, altura, vel_jugador, getup, cool) ',_run(3.5,8,0.0).miss)
	for aim in [-1.0,0.0,1.0]:
		var r=_run(3.5,8,aim)
		print("DIRECCION aim=",aim," golpes=",r.ok," botes_en_pista_rival=",r.nland," x_medio_de_bote_m=",snappedf(r.ang,0.1)," fuera=",r.outs)
		print("PUNTOS aim=",aim," ",r.xz)
	quit()
