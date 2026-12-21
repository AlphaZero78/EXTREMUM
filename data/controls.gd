extends RefCounted
## These are full command ids. Keys such as "page:tech" must survive a
## round trip through the settings page, including the colon in the name.
const DEFAULTS={
	"toggle":KEY_SPACE,"roads":KEY_Y,
	"page:build":KEY_B,"page:crew":KEY_R,
	"page:tech":KEY_T,"page:council":KEY_L,
	"page:region":KEY_M,"register":KEY_N,
	"heat":KEY_H,"page:history":KEY_J,
	"page:goals":KEY_G,"street":KEY_V,
	"page:guide":KEY_F1,"hud":KEY_TAB,
	"flip:full":KEY_F11,"photo":KEY_F12,
	"move_w":KEY_W,"move_s":KEY_S,
	"move_a":KEY_A,"move_d":KEY_D,
	"move_q":KEY_Q,"move_e":KEY_E,
	"focus":KEY_F,"overview":KEY_HOME,
	"speed:1":KEY_1,"speed:4":KEY_2,
	"speed:8":KEY_3,"speed:16":KEY_4,
	"speed:0":KEY_0,"speed:48":KEY_5
}
const TITLES={
	"toggle":"暂停或继续","roads":"修路",
	"page:build":"建设","page:crew":"劳动力",
	"page:tech":"科研","page:council":"公议厅",
	"page:region":"区域地图","register":"人口与安置",
	"heat":"供热图","page:history":"镇志",
	"page:goals":"战役目标","street":"走上街头",
	"page:guide":"新手手册","hud":"隐藏界面",
	"flip:full":"全屏","photo":"截图",
	"move_w":"向前移动","move_s":"向后移动",
	"move_a":"向左移动","move_d":"向右移动",
	"move_q":"向左旋转","move_e":"向右旋转",
	"focus":"查看近处","overview":"回到全景",
	"speed:1":"正常速度","speed:4":"4 倍速",
	"speed:8":"8 倍速","speed:16":"16 倍速",
	"speed:0":"慢速观察","speed:48":"48 倍速"
}
const RESERVED=[KEY_NONE,KEY_UNKNOWN,KEY_ESCAPE,KEY_ENTER,KEY_KP_ENTER,KEY_SHIFT,KEY_CTRL,KEY_ALT,KEY_META,KEY_CAPSLOCK,KEY_NUMLOCK,KEY_SCROLLLOCK]

static func allowed(k:int)->bool:
	return k>0 and k not in RESERVED and (k & KEY_MODIFIER_MASK)==0 and not OS.get_keycode_string(k).is_empty()

static func label(k:int)->String:
	if k==KEY_SPACE:return "空格"
	return OS.get_keycode_string(k)

static func read(cfg:ConfigFile)->Dictionary:
	var use={}
	var taken={}
	var invalid=[]
	for id in DEFAULTS:
		var k=cfg.get_value("keys",id,DEFAULTS[id])
		if typeof(k)!=TYPE_INT or not allowed(k) or k in taken:
			invalid.append(id)
			continue
		use[id]=k
		taken[k]=true
	# A damaged binding cannot make the whole menu unusable. Repair just
	# the missing commands, preferring the original key whenever possible.
	for id in invalid:
		for k in [DEFAULTS[id]]+DEFAULTS.values():
			if not taken.has(k):
				use[id]=k
				taken[k]=true
				break
	var ordered=DEFAULTS.duplicate()
	ordered.merge(use,true)
	return ordered
