extends "res://sim/acts.gd"
## Compact operating records. Each season owns no more than 184 rows,
## including any change between the production cycle and the closing bell.
const ACCOUNTS=["coal","water","food","steel","parts","heat"]
const STRIDE=52
func close_shift(turn:int,q:Dictionary) -> void:
	Book.finish(s)
	if previewing:return
	if has_clock():keep_receipt(s.live.history.back(),turn)
	var season=str(q.calendar.season)
	var d=s.docket
	if not d.shiftbooks.has(season):d.shiftbooks[season]=[turn,PackedInt32Array()]
	var book=d.shiftbooks[season]
	var packed=PackedInt32Array()
	var created=[q.coal_prod,q.water_prod,q.food_prod,q.steel,q.parts,q.charge]
	var consumed=[q.gen+q.melt+q.hot.burn,q.for_works+q.water_use-q.water_gap,q.food_use-q.food_gap,0,0,q.hot.discharge]
	for i in ACCOUNTS.size():
		var kind=ACCOUNTS[i]
		var transfer=s.stock[kind]-q.next[kind]+q.get("external",{}).get(kind,0)
		var initial=q.prev[kind]
		if has_clock():
			var receipt=s.live.history.back()
			initial=receipt.before[kind]
			transfer=receipt.transfers.get(kind,0)
		packed.append_array(PackedInt32Array([initial,created[i],consumed[i],q.lost[kind],transfer,s.stock[kind]]))
	packed.append_array(PackedInt32Array([q.weather.temp,q.weather.wind,q.water_gap,q.food_gap,q.hot.gap,q.hot.gross,q.hot.geo,q.gen,q.melt,q.hot.burn]))
	for j in 3:
		packed.append(q.hot.need[j])
		packed.append(q.hot.received[j])
	book[1].append_array(packed)
	if q.hot.gap>0 or q.water_gap>0 or q.food_gap>0:
		# Ranges of consecutive shortfalls are more useful than hundreds of alarms.
		var mask=0
		for i in 3:
			if q.hot.short[i]>0:mask|=1<<i
		if q.water_gap>0:mask|=8
		if q.food_gap>0:mask|=16
		if not d.alerts.is_empty() and d.alerts[-1][1]==turn-1 and d.alerts[-1][2]==mask:
			d.alerts[-1][1]=turn
		else:d.alerts.append([turn,turn,mask])

func balance_at(turn:int) -> PackedInt32Array:
	if turn<0 or turn>=s.turn:return PackedInt32Array()
	var book=s.docket.shiftbooks.get(str(D.clock(turn).season),[])
	if book.is_empty() or turn<book[0]:return PackedInt32Array()
	var from=(turn-book[0])*STRIDE
	return book[1].slice(from,from+STRIDE)

func change_season(turn:int,amount:int) -> int:
	var phase=clampi(D.clock(turn).season+amount,0,79)
	return clampi(floori(phase/4.)*730+D.PLANNING[phase%4],0,maxi(0,s.turn-1))

func next_strain(turn:int,direction:int) -> int:
	var spans=s.docket.alerts
	if spans.is_empty():return turn
	for j in spans.size():
		var span=spans[j] if direction>0 else spans[-1-j]
		if (direction<0 and span[0]<turn) or (direction>0 and span[0]>turn):return span[0]
	return spans[0][0] if direction>0 else spans[-1][0]
# Only the most recent fourteen days are kept as open dictionaries. An
# immutable, per-season table stores earlier named lines, including zero-turn
# decisions, without repeating the same station names for twenty years.
func keep_receipt(book:Dictionary,turn:int):
	if not s.docket.has("receipts"):
		s.docket["receipts"]={"start":turn,"names":[],"labels":{},"pages":{}}
	var shelf=s.docket.receipts
	var season=str(D.clock(turn).season)
	if not shelf.pages.has(season):shelf.pages[season]=[turn,PackedInt32Array(),PackedInt32Array()]
	var page=shelf.pages[season]
	page[1].append(page[2].size())
	var buffer=PackedInt32Array()
	for i in ACCOUNTS.size():
		var amounts=book.lines.get(ACCOUNTS[i],{})
		for name in amounts:
			var count=amounts[name]
			if count==0:continue
			if not shelf.labels.has(name):
				shelf.labels[name]=shelf.names.size()
				shelf.names.append(name)
			buffer.append(shelf.labels[name]*6+i)
			buffer.append(count)
	page[2].append_array(buffer)

func first_receipt()->int:
	if not has_clock():return s.turn
	var take=s.turn-s.live.get("history",[]).size()
	return mini(take,int(s.docket.get("receipts",{}).get("start",s.turn)))

func detailed_at(turn:int)->Dictionary:
	if not has_clock() or turn<0 or turn>=s.turn:return {}
	var recent=s.live.get("history",[])
	if turn>=s.turn-recent.size():return recent[turn-s.turn]
	var shelf=s.docket.get("receipts",{})
	if shelf.is_empty() or turn<shelf.start:return {}
	var page=shelf.pages.get(str(D.clock(turn).season),[])
	if page.size()<3:return {}
	var row=turn-page[0]
	if row<0 or row>=page[1].size():return {}
	var packed=balance_at(turn)
	if packed.size()!=STRIDE:return {}
	var slip=Book.start({},turn)
	slip["end"]={}
	for i in ACCOUNTS.size():
		slip.before[ACCOUNTS[i]]=packed[i*6]
		slip.end[ACCOUNTS[i]]=packed[i*6+5]
		slip.transfers[ACCOUNTS[i]]=packed[i*6+4]
	var next=page[1][row+1] if row+1<page[1].size() else page[2].size()
	if next>page[2].size():return {}
	for j in range(page[1][row],next-1,2):
		var mark=page[2][j]
		if mark<0 or int(mark/6)>=shelf.names.size():return {}
		Book.add(slip,ACCOUNTS[mark%6],shelf.names[int(mark/6)],page[2][j+1])
	return slip
