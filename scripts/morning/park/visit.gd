extends SubViewport
const SeasonClock = preload("res://scripts/morning/seasons/calendar.gd")
const Bank = preload("res://scripts/morning/park/bank.gd")
const Actor = preload("res://scripts/bear3d_lab/actor.gd")
const Tailor = preload("res://scripts/morning/closet/tailor.gd")
const RideStage = preload("res://scripts/morning/ride/stage.gd")
const Duet = preload("res://scripts/morning/stroll/duet.gd")
var actors:Array[Actor] = []
var camera := Camera3D.new()
var hands := Duet.new()
var age := 0.
var drag := false
var speech := 3.
var flash := 0.
var contacts:Array[MeshInstance3D] = []
var photo_kind := "swing"
var saved_basename := ""
var line := ""

func setup(l,landscape:Node3D,platform:Node3D) -> void:
	own_world_3d = true
	size = Vector2i(1280,720)
	msaa_3d = Viewport.MSAA_4X
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(landscape)
	landscape.weather = SeasonClock.sky(l)
	if landscape is Bank: landscape.time_of_year = SeasonClock.season(l.day)
	landscape.build(l.minutes>=990)
	for i in 2:
		var a := Actor.new("yier" if i==0 else "bubu")
		platform.add_child(a)
		a.set_nap_size(1024)
		a.apply_light_response(.042,.205,.83,.82)
		actors.append(a)
		var contact := RideStage.contact(Vector2(1.88,1.11))
		contacts.append(contact)
		platform.add_child(contact)
		contact.position = Vector3((i*2-1)*1.08,.009,-.036)
	Tailor.dress(actors,l)
	add_child(camera)
	camera.fov = 40.
	camera.far = 120.
	camera.make_current()

func say(text:String) -> void:
	line = text
	speech = 2.55

func photo(c,minutes:int=-1) -> bool:
	if c.album.is_empty() or DirAccess.make_dir_recursive_absolute(c.album)!=OK: return false
	var shot := get_texture().get_image()
	if not shot or shot.get_size()!=size: return false
	var stamp := Time.get_datetime_string_from_system().replace(":","-")
	if minutes<0: minutes = c.life.minutes
	var name := "%s-%s-%d-d%d-m%d.png"%[photo_kind,stamp,Time.get_ticks_usec(),c.life.day,minutes]
	if shot.save_png(c.album.path_join(name))!=OK: return false
	saved_basename = name
	return true
