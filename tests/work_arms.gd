extends "res://tests/arm_limits.gd"
## Only the two new sets of working poses. Sample both arms, every type
## of winter coat, the contact surface, joint changes and bone lengths.
func run():
	root.add_child(stage)
	stage.add_child(camera)
	var devices=preload("res://world/people/workbench.gd").new()
	var worst=.0
	var focus=""
	for job in ["water","shop","carpenter"]:
		for role in Life.CITIZENS:
			var body=Figure.new()
			var idx=Life.CITIZENS.find(role)
			stage.add_child(body)
			body.equip(14+idx,role,Uniform,material,1.,1.16,Vector4.ONE)
			body.layer=1
			devices.prepare(body,job)
			var name_id=job+"/"+role
			for i in range(180):
				var t=i/float(FPS)
				devices.gesture(body,t)
				body.pose(.0,.0,t,.47+.377*sin(3.*t))
				var hand=body.get_bone_global_pose(12 if body.tool_hand==0 else 15)
				var center=hand*Vector3(.018 if body.tool_hand==0 else -.018,-.093,-.008)
				var gap=body.work_contact.distance_to(center)
				if gap>worst:
					worst=gap
					focus=name_id
				inspect(name_id,body,t)
	for label in report:
		var m=report[label]
		for k in m:
			if not totals.has(k) or totals[k][0]<m[k][0]:
				totals[k]=[m[k][0],label,m[k][1]]
		if m.bend[0]>63. or m.wrist[0]>68. or m.step_wrist[0]>11. or m.step_elbow[0]>9. or m.length_error_mm[0]>.03:
			catches.append(label)
	for k in totals:print(k," %.3f  %s  t=%.3f"%totals[k])
	print("Moving tool contact: max error %.3f mm  "%(worst*1000.),focus)
	print("Work poses ",samples," arm sets ",report.size()," flagged ",catches.size()," ",catches.slice(0,6))
	quit(1 if worst>.015 or not catches.is_empty() else 0)
