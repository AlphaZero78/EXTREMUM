extends RefCounted
## A forecast compares shifts using today's buildings, crews, fuel and circuits.
## It never runs the campaign or exposes exact weather outside the observation range.
const D=preload("res://data/catalog.gd")

static func period(game,live:Dictionary,lesson:bool,at:int)->Dictionary:
	var now:int=game.s.turn
	var cal:Dictionary={"year":1,"q":2,"day":int(at/2)+1,"night":bool(at%2)} if lesson else D.clock(at)
	var weather:Dictionary
	var error:=0
	var seasonal:=false
	var ahead:=int(at/2)-int(now/2)
	if at==now:
		weather=live.weather.duplicate()
	elif lesson:
		weather={"temp":-12 if at<3 else -21,"wind":7 if at>=3 else 0,"storm":.66 if at>=3 else .18}
	elif at>=14402 and at<D.REOPEN:
		# The public warning for the final seven nights.
		weather={"temp":-47 if cal.night else -42,"storm":1.,"wind":live.weather.wind}
		error=3
	elif ahead<=2 or game.tech("F1"):
		var reading=game.temp_forecast(at)
		var step=2 if game.tech("F1") else 5
		weather={"temp":roundi(float(reading.temp)/step)*step,"wind":reading.wind,"storm":roundf(reading.storm*4.)*.25}
		error=1 if step==2 else 4
	else:
		var phase=(cos((float(at%730)/730.-.125)*TAU)+1.)*.5
		var mean=lerpf(D.WINTER[cal.year-1],D.SUMMER[cal.year-1],phase)
		weather={"temp":roundi(mean)+(-3 if cal.night else 0),"wind":live.weather.wind,"storm":.46*(1.-phase)}
		seasonal=true
		error=6
	return {"at":at,"calendar":cal,"weather":weather,"error":error,"seasonal":seasonal}

static func days(game,live:Dictionary,lesson:bool)->Array:
	var result=[]
	var start:int=game.s.turn-game.s.turn%2
	for at in range(start,mini(start+14,6 if lesson else D.END),2):
		var am=period(game,live,lesson,at)
		var pm=period(game,live,lesson,at+1)
		var first=pm if at<game.s.turn else am
		var low=mini(first.weather.temp-first.error,pm.weather.temp-pm.error)
		var high=maxi(first.weather.temp+first.error,pm.weather.temp+pm.error)
		result.append({"at":at,"temp":first.weather.temp,"low":low,"high":high,"storm":maxf(first.weather.storm,pm.weather.storm),"shifts":[am,pm]})
	return result

static func compare(game,live:Dictionary,lesson:bool,window:Dictionary)->Dictionary:
	var snap=window.duplicate(true)
	var s:Dictionary=game.s
	var coal:int=maxi(0,s.stock.coal-live.gen)
	if lesson:
		var need=8 if snap.at<3 or s.school_use or s.notes.order=="move" else 12
		var cap:int=live.hot.max
		var estimate=game.pipe_plan(need,2,cap,coal)
		estimate.merge({"demand":need,"max":cap,"gap":estimate.unmet})
		snap["hot"]=estimate
	else:
		# Hold the current production schedule fixed and vary the weather only.
		coal=maxi(0,s.stock.coal+live.potential_coal-live.gen-live.melt)
		snap["hot"]=game.heat_report(snap.weather,live.electric,coal,s.stock.heat)
	return snap
