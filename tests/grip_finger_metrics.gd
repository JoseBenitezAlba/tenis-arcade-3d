extends SceneTree
# Distancia de articulaciones de dedos al eje del mango (en el marco de la mano), mano derecha.
func _initialize(): call_deferred("run")
func run():
	var host = load("res://scripts/main.gd").new(); host._register_inputs()
	var mv := MatchView.new(); mv.set_meta("surface", "clay")
	mv.setup({"demo": true, "surface": "clay", "AIP": host.DIFF_PARAMS[1], "sets_to_win": 1}); root.add_child(mv)
	await process_frame
	var a = mv.rigs[0]; var sk: Skeleton3D = a.skel
	for i in 8: mv._physics_process(1.0/60)
	await process_frame
	if OS.get_environment('SWEEP')!='':
		var d0:Vector3=Vector3(-0.288,0.378,-0.879).normalized()
		var rest1:Vector3=sk.get_bone_rest(sk.find_bone('Thumb2_R')).origin
		var best:=1e9; var bs:=''
		var axes:=[]
		for x in [-1,-0.5,0,0.5,1]:
			for y in [-1,-0.5,0,0.5,1]:
				for z in [-1,-0.5,0,0.5,1]:
					if x==0 and y==0 and z==0: continue
					axes.append(Vector3(x,y,z).normalized())
		for ax in axes:
			for a1 in [0.4,0.8,1.2,1.6]:
				for a2 in [0.0,0.5,1.0,1.5]:
					for a3 in [0.0,0.5,1.0,1.5]:
						OS.set_environment('THUMB_AX','%f,%f,%f,%f,%f,%f'%[ax.x,ax.y,ax.z,a1,a2,a3]); a._real_grip()
						var iv:=sk.get_bone_global_pose(a.racket_hand_idx).affine_inverse()
						var g2:Transform3D=iv*sk.get_bone_global_pose(sk.find_bone('Thumb2_R'))
						var g3:Transform3D=iv*sk.get_bone_global_pose(sk.find_bone('Thumb3_R'))
						var tip:Vector3=g3.origin+g3.basis*(rest1.normalized()*0.03)
						var r2:=func(p:Vector3)->float:
							var vv:Vector3=p-a._fist_center_hand
							return (vv-d0*vv.dot(d0)).length()
						var cost:float=absf(r2.call(g2.origin)-0.03)+absf(r2.call(g3.origin)-0.028)+absf(r2.call(tip)-0.028)
						var al:float=(tip-a._fist_center_hand).dot(d0)
						cost+=absf(al+0.01)*0.5
						if cost<best: best=cost; bs='%s a=%s/%s/%s mid=%.3f tip=%.3f along=%.3f'%[ax,a1,a2,a3,r2.call(g2.origin),r2.call(tip),al]
		print('SWEEPBEST ',best,' ',bs)
		quit(); return
	a._real_grip()
	var inv := sk.get_bone_global_pose(a.racket_hand_idx).affine_inverse()
	var d: Vector3 = Vector3(-0.288,0.378,-0.879).normalized()
	var c: Vector3 = a._fist_center_hand
	for n in ["Index2_R","Index3_R","Middle2_R","Middle3_R","Ring2_R","Ring3_R","Pinky1_R","Pinky2_R","Pinky3_R","Thumb1_R","Thumb2_R"]:
		var p: Vector3 = inv * sk.get_bone_global_pose(sk.find_bone(n)).origin
		var v: Vector3 = p - c; var r := (v - d * v.dot(d)).length()
		print("GRIP ", n, " dist_eje_cm=", snappedf(r*100, 0.01), " along_cm=", snappedf(v.dot(d)*100,0.01))
	quit()
