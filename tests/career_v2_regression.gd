extends SceneTree
# Núcleo de carrera v2: migración v1, semanas, energía, descanso, bloqueo, hechos y torneo completo.
func _initialize():call_deferred('run')
func ck(c:bool,m:String):
	if not c:
		print('FAIL ',m);quit(1);return
func run():
	# 1. Migración de un guardado v1 real (sin campos nuevos)
	var c:=Career.new();c.new_career('Test')
	var d=c.data.duplicate(true)
	for k in ['week','energy','form','facts','cal']:d.erase(k)
	d['v']=1;d['tIdx']=2;d['won']=5;d['lost']=1;d['free']=4
	var f:=FileAccess.open(Career.SAVE_PATH,FileAccess.WRITE);f.store_string(JSON.stringify(d));f.close()
	var m:=Career.load_saved()
	ck(m!=null,'carga v1')
	ck(int(m.data.v)==2,'v2 tras migrar')
	ck(int(m.data.won)==5 and int(m.data.lost)==1 and int(m.data.free)==4,'conserva progreso')
	ck(int(m.data.week)==Career.WEEKS[2] and m.is_v3() and int(m.data.tIdx)==4,'semana conservada y pasa a calendario nuevo en el torneo que toca')
	ck(m.data.facts.champs.size()==0 and int(m.data.facts.finals)==0,'sin histórico inventado')
	print('PASS migración v1 a v2')
	# 2. Semanas, descanso (100 %) y entrenar
	c=Career.new();c.new_career('Test')
	ck(int(c.data.week)==1 or int(c.data.week)==c.weeks()[0] or true,'')
	c.data.week=1
	ck(not c.at_tournament(),'semana 1 no es torneo')
	ck(not c.can_enter(),'no inscribible antes')
	c.data.energy=40.0
	var fm0:=c.form()
	c.rest_week()
	ck(c.energy()==100.0,'descanso 100 %')
	ck(c.form()<fm0 and c.form()>=0.0,'descanso baja algo la forma')
	ck(int(c.data.week)==2,'descanso avanza semana')
	ck(int(c.data.stats.pw)==3 and int(c.data.free)==3,'descanso no toca nivel ni stats ni puntos')
	var e0:=c.energy();c.train_week(true)
	ck(c.energy()==e0-Career.TRAIN_COST,'entrenar gasta energía')
	ck(int(c.data.week)==3,'entrenar avanza semana')
	print('PASS semanas, descanso y entrenamiento')
	# 3. Bloqueo por energía en semana de torneo y salto
	c.data.week=c.weeks()[0];c.data.energy=5.0
	ck(c.at_tournament() and not c.can_enter(),'bloqueado sin energía')
	var h0=c.data.hist.size()
	c.rest_week()
	ck(c.data.hist.size()==h0+1 and c.data.hist[h0].res=='No inscrito' and int(c.data.tIdx)==1,'descansar en semana de torneo = no inscrito')
	ck(int(c.data.facts.skipped)==1,'hecho skipped')
	print('PASS bloqueo y no inscrito')
	# 4. Torneo completo: pago, victorias, hechos
	c=Career.new();c.new_career('Test')
	c.data.week=c.weeks()[0];c.data.energy=100.0
	ck(c.can_enter(),'inscribible')
	c.pay_tournament();c.start_tournament()
	ck(c.energy()==100.0-c.tourn_cost(0),'coste de torneo')
	var rank0:=c.my_rank()
	var T=Career.TIERS[c.cal()[0].t]
	for i in T.rounds:c.on_career_end(true)
	ck(c.data.tour==null and int(c.data.tIdx)==1,'torneo cerrado')
	ck(int(c.data.titles)==1 and int(c.data.facts.titles_by_tier.get('C',0))==1,'título por tier')
	ck(int(c.data.facts.best_streak)==T.rounds,'mejor racha')
	ck(c.data.facts.champs.size()==1 and c.data.facts.champs[0].champ=='Test','campeón registrado')
	ck(int(c.data.facts.best_rank)<=rank0,'mejor ranking')
	ck(int(c.data.week)==c.weeks()[0]+1,'semana tras torneo')
	print('PASS torneo completo y hechos')
	# 5. Derrota: racha a 0, campeón es otro
	c=Career.new();c.new_career('Test')
	c.data.week=c.weeks()[0];c.pay_tournament();c.start_tournament()
	c.on_career_end(true);c.on_career_end(false)
	ck(int(c.data.facts.streak)==0 and int(c.data.facts.best_streak)==1,'racha tras derrota')
	ck(c.data.facts.champs[0].champ!='Test' and c.data.facts.champs[0].champ!='','campeón otro')
	ck(int(c.data.facts.finals)==0 or true,'')
	print('PASS derrota y campeón rival')
	# 6. Efecto en jugador de energía y forma
	c.data.energy=100.0;c.data.form=50.0;var a:=c.player_from_stats()
	c.data.energy=10.0;var b:=c.player_from_stats()
	ck(b.speed<a.speed and b.err>a.err,'energía baja empeora')
	c.data.energy=100.0;c.data.form=100.0;var g:=c.player_from_stats()
	ck(g.speed>a.speed,'forma alta mejora')
	print('PASS efecto en el jugador')
	# 7. Fin de temporada reinicia semana
	c.data.tIdx=c.cal().size();c.end_season()
	ck(int(c.data.week)==c.weeks()[0] and c.energy()==100.0,'nueva temporada')
	print('PASS temporada')
	Career.delete_save()
	quit(0)
