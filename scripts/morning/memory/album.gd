extends RefCounted
## Shared keepsakes live beside the original, unmodified river PNGs. The daily
## checkpoint can be rewound without rewinding the player's photographs.
const PREFS := "keepsakes.json"
const PLACES := {"swim":"松果游泳馆","claw":"松果精品娃娃机","karaoke":"松果 KTV","bbq":"河滩烧烤","ski":"白杉滑雪场","alpine":"白杉雪山","onsen":"柚汤温泉","liner":"星潮号游轮","abroad":"蓝钟国风铃城","villa":"我们的新家","party":"家里的聚会","season":"松果镇四季","river":"滨河步道","mall":"松果商场","cafe":"松果咖啡","bakery":"烘焙坊","snackbar":"小吃店","restaurant":"街角餐厅","style":"双熊衣柜","swing":"公园秋千",
	"express":"海风号列车","seaside":"晴海市","beach":"晴海沙滩","hotel":"听海旅店",
	"air":"松果航空","island":"云朵岛","roastery":"两颗豆子",
	"kitten":"家里的小猫","puppy":"家里的小狗","garden":"阳台小农场","drive":"风车湖自驾","camp":"星松营地",
	"pier":"云朵栈道","sundae":"云朵冰铺","reef":"玻璃船","beacon":"爱心灯塔",
	"bus":"松果巴士","metro":"地铁一号线","neighbors":"松果街坊","lake":"湖上合影","kite":"一起放风筝","disc":"草地飞盘","picnic":"双熊野餐"}
var directory := ""
var stars := {}
var framed := ""
var print_image: ImageTexture
var names: Array[String] = []
var only_stars := false
var index := 0
var picture: ImageTexture
var notice := ""

func current() -> String:
	return names[index] if index>=0 and index<names.size() else ""

func caption() -> String:
	var stem := current().get_basename()
	var parts := stem.split("-")
	if parts.size()>=3 and parts[-2].begins_with("d") and parts[-1].begins_with("m"):
		var day := parts[-2].substr(1).to_int()
		var minutes := parts[-1].substr(1).to_int()
		if day>0 and minutes>=0 and minutes<1440:
			return "第 %d 天    %02d:%02d"%[day,minutes/60,minutes%60]
	# Phase E names stored the device timestamp but no in-game day.
	if stem.length()>=25 and stem[16]=="T":
		return stem.substr(6,10).replace("-",".")+"    "+stem.substr(17,5).replace("-",":")
	return "河边的回忆"

static func location(file:String) -> String:
	return PLACES.get(file.get_slice("-",0),"滨河步道")

func _valid(name:String) -> bool:
	return name.contains("-") and name.get_slice("-",0) in PLACES and name.ends_with(".png") and name==name.get_file() and not name.contains("\\")

func _load_photo(name:String,small:bool) -> ImageTexture:
	if not _valid(name): return null
	var dir := DirAccess.open(directory)
	if not dir or dir.is_link(name) or not dir.file_exists(name): return null
	var f := FileAccess.open(directory.path_join(name),FileAccess.READ)
	if not f or f.get_length()<45 or f.get_length()>8388608: return null
	f.big_endian = true
	if f.get_32()!=0x89504e47 or f.get_32()!=0x0d0a1a0a: return null
	f.seek(16)
	if f.get_32()!=1280 or f.get_32()!=720: return null
	f.seek(0)
	var image := Image.new()
	if image.load_png_from_buffer(f.get_buffer(f.get_length()))!=OK: return null
	if small: image.resize(160,90,Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(image)

func restore(folder:String) -> void:
	directory = folder
	stars.clear()
	framed = ""
	print_image = null
	if folder.is_empty(): return
	var dir := DirAccess.open(folder)
	if not dir or not dir.file_exists(PREFS) or dir.is_link(PREFS): return
	var f := FileAccess.open(folder.path_join(PREFS),FileAccess.READ)
	if not f or f.get_length()>1048576: return
	var parsed := JSON.new()
	if parsed.parse(f.get_as_text())!=OK: return
	var data = parsed.data
	if not data is Dictionary: return
	if data.get("stars") is Array:
		for name in data.stars:
			if name is String and _valid(name) and dir.file_exists(name): stars[name] = true
	if data.get("frame") is String:
		print_image = _load_photo(data.frame,true)
		if print_image: framed = data.frame

func _save() -> bool:
	var dir := DirAccess.open(directory)
	if not dir or dir.is_link(PREFS+".tmp"): return false
	var f := FileAccess.open(directory.path_join(PREFS+".tmp"),FileAccess.WRITE)
	if not f: return false
	f.store_string(JSON.stringify({"stars":stars.keys(),"frame":framed}))
	f.flush()
	var ok := f.get_error()==OK
	f.close()
	return ok and dir.rename(PREFS+".tmp",PREFS)==OK

func browse(folder:String,from_frame:=false) -> void:
	restore(folder)
	only_stars = false
	_list(framed if from_frame else "")

func _list(preferred:String) -> void:
	names.clear()
	var dir := DirAccess.open(directory) if directory!="" else null
	if dir:
		for name in dir.get_files():
			if _valid(name) and not dir.is_link(name) and (not only_stars or name in stars):
				names.append(name)
	names.sort_custom(func(a:String,b:String): return a.substr(a.find("-")+1).naturalnocasecmp_to(b.substr(b.find("-")+1))>0)
	index = maxi(0,names.find(preferred))
	turn(0)

func turn(step:int) -> void:
	notice = ""
	picture = null
	while not names.is_empty():
		index = posmod(index+step,names.size())
		picture = _load_photo(current(),false)
		if picture: return
		names.remove_at(index)
		if step>=0: step = 0

func apply(id:String) -> void:
	var name := current()
	match id:
		"album_prev": turn(-1)
		"album_next": turn(1)
		"album_filter":
			only_stars = not only_stars
			_list(name)
		"album_star","album_frame":
			if not picture: return
			var old := framed
			var liked := stars.has(name)
			var thumb:ImageTexture
			if id=="album_frame" and framed!=name: thumb = _load_photo(name,true)
			if (id=="album_frame" and framed!=name and not thumb) or not FileAccess.file_exists(directory.path_join(name)):
				browse(directory)
				notice = "找不到这张合影了"
				return
			if id=="album_frame":
				framed = "" if framed==name else name
			elif liked: stars.erase(name)
			else: stars[name] = true
			if not _save():
				framed = old
				if liked: stars[name] = true
				else: stars.erase(name)
				notice = "保存失败，请检查相册目录"
				return
			if id=="album_frame":
				print_image = thumb if framed!="" else null
				notice = "放在客厅窗台啦" if framed!="" else "已从相框取下"
			elif only_stars and liked: _list("")
			else: notice = "取消收藏了" if liked else "收藏好啦"
