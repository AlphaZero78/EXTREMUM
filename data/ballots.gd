extends RefCounted
## Historical votes are immutable. The list below is a view of existing save
## data, including the special housing decision made in a letter. It never
## recalculates popular support or asks today's delegate to stand in.

const D=preload("res://data/catalog.gd")

static func announcement(key:String,side:int,prior:int,approved:bool)->Array:
	if not approved:
		return ["repeal_lost" if side<0 else ("vote_lost" if prior<0 else "amend_lost")]
	if side<0:
		if prior<0:return []
		return ["repeal_"+key.to_lower()+"_"+str(prior)]
	var code=key.to_lower()+"_"+str(side)
	return [("amend_" if prior>=0 else "law_")+code,"response_"+code]

static func housing_index(state:Dictionary)->int:
	# The letter can assign a standing rule directly. Its roll call records
	# opinions, including when fewer than five representatives supported it.
	var side=state.get("choices",{}).get("home",-1)
	if side not in [0,1]:return -1
	var at_turn=-1
	for k in state.get("transcripts",{}):
		if state.transcripts[k].get("key","")!="home":continue
		if int(k)>=0 and int(k)<state.decisions.size():at_turn=state.decisions[int(k)][0]
		break
	if at_turn<0:return -1
	for i in range(state.hearings.size()-1,-1,-1):
		var rec=state.hearings[i]
		if rec[0]<at_turn:break
		if rec[0]==at_turn and rec[1]=="L01" and rec[2]==side:return i
	return -1

static func book(state:Dictionary)->Array:
	var pages=[]
	var rules={}
	var assigned=housing_index(state)
	for j in state.hearings.size():
		var row=state.hearings[j]
		var key:String=row[1]
		var side=int(row[2])
		var prior=int(rules.get(key,-1))
		var yes=int(row[4])
		var issued=j==assigned
		var passed=issued or yes>=5
		var leaf=prior if side<0 else side
		var title=D.LAWS[key][1+2*leaf] if leaf>=0 else D.LAWS[key][0]
		var kind="废止" if side<0 else ("修订" if prior>=0 and not issued else "新法")
		var label="签发" if issued else "通过" if passed else "未通过"
		var name=("废止" if side<0 else "")+title
		var voices=row[3] if row[3] is Array else []
		var notice=announcement(key,side,-1 if issued else prior,passed)
		pages.append({"pos":j,"turn":int(row[0]),"topic":key,"side":side,"prior":prior,
			"leaf":leaf,"name":name,"label":label,"kind":kind,"passed":passed,
			"assigned":issued,"yes":yes,"seats":voices,"notice":notice})
		if passed:rules[key]=side
	return pages

static func full_roll(page:Dictionary)->bool:
	if page.is_empty() or page.seats.size()!=9:return false
	for seat in page.seats:
		if not seat is Array or seat.size()<6:return false
	return true
