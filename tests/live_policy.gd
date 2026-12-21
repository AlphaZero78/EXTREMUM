extends "res://tests/pilot.gd"
## Update the route examples for explicit shifts at individual facilities.
## All changes are ordinary actions, including assignments to new buildings.
func balance():
	var budget=g.max_teams()
	var heat=min(10,1+g.built("plant")+g.built("geo")+g.built("exchanger"))
	var wanted={"water":2,"food":5,"mine":5,"rail":1,"build":1,"shop":1,"care":1,"study":1,"heat":heat}
	if g.built("water")>0 and g.tech("C4"):wanted.water=1
	if g.built("farm")>=3:wanted.food=4
	if g.built("pit")>0:wanted.mine=4
	if g.built("lab")>0:wanted.study=mini(3,1+g.built("lab"))
	if g.s.turn>11680 and g.tech("F5"):wanted.study=1
	var total=wanted.values().reduce(func(a,b):return a+b,0)
	if total>budget:
		for kind in ["study","shop","mine","food","water"]:
			while total>budget and wanted[kind]>(3 if kind in ["food","mine"] else 1):
				wanted[kind]-=1
				total-=1
	wanted.shop=clampi(1+budget-total,1,3)
	for id in wanted:
		while g.s.jobs[id]>wanted[id]:
			if not command("work",id,-1):break
	for id in ["heat","water","care","mine","food","rail","build","shop","study"]:
		while g.s.jobs[id]<wanted[id] and budget>g.team_total():
			if not command("work",id,1):break
	# Transfer from the parent when a new site was waiting for a crew.
	for key in g.s.budget:
		var kind=g.s.budget[key]
		if not kind in g.SATELLITES:continue
		var post="site_"+key
		var job=g.work_type(post)
		var source=g.BASES[job]
		var limit=0 if job=="food" or job=="water" and g.tech("C4") else 1
		if g.crew_at(post).is_empty() and g.crew_at(source).size()>limit:command("transfer",source+","+post)
