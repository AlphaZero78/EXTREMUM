extends SceneTree
const Driver=preload("res://tests/valley_player.gd")
func _initialize():
	var options=OS.get_cmdline_user_args()
	var p=Driver.new()
	p.prepare("heat" if not options.size() else options[0])
	p.opening("mill" in options)
	if not p.errors.size():p.play_to(int(options[1]) if options.size()>=2 else 14600)
	p.report()
	if p.s.ended and p.c.shift<14600:p.errors.append("campaign ended early")
	quit(1 if p.errors.size() else 0)
