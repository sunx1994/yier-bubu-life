extends MultiMeshInstance3D
## One batch of soft additive sparks. Positions use seconds from each shell's launch.
const WAVES := [
	[.1,-10.,4.3,4.4,Color("ffb24e"),false],
	[1.26,11.,3.3,5.5,Color("5feeff"),false],
	[2.42,-16.,1.4,3.65,Color("abffe5"),false],
	[3.25,15.,4.18,3.25,Color("fff3b2"),false],
	[4.34,-10.,3.97,5.51,Color("ff254d"),true],
	[4.67,10.,3.97,5.51,Color("ff9112"),true],
	[6.46,-16.,.4,3.1,Color("fff9c0"),false],
	[6.78,16.,.5,3.48,Color("ff9baa"),false]]
const LIFE := 11.
const COUNT := 76
var used := 0
var rays:Array[Vector3] = []
var hearts:Array[Vector3] = []

func _init() -> void:
	var program := Shader.new()
	program.code = """
shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_disabled, fog_disabled;
varying vec4 shade;
void vertex() { shade=COLOR; }
void fragment() {
	float d=length(UV*2.-1.);
	ALBEDO=shade.rgb*1.43;
	ALPHA=shade.a*(exp(-6.0*d*d)*.7+exp(-66.0*d*d));
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = program
	var quad := QuadMesh.new()
	quad.material = mat
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = quad
	multimesh.instance_count = COUNT*5*WAVES.size()
	multimesh.visible_instance_count = 0
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for j in COUNT:
		var a := j*TAU/COUNT
		hearts.append(Vector3(pow(sin(a),3.),(13.*cos(a)-5.*cos(2.*a)-2.*cos(3.*a)-cos(4.*a))/16.,.11*sin(4.*a)))
		var r := .91+.09*cos(j*13.6) if j%3 else .65
		rays.append(Vector3(cos(a)*r,sin(a)*r,sin(a*7.)*.36))

func _spark(at:Vector3,size:float,color:Color) -> void:
	multimesh.set_instance_transform(used,Transform3D(Basis.from_scale(Vector3.ONE*size),at))
	multimesh.set_instance_color(used,color)
	used += 1

func show_at(seconds:float) -> void:
	used = 0
	for row in WAVES:
		var t:float = seconds-row[0]
		if t<0. or t>=3.88: continue
		var center := Vector3(row[1],row[2],-19.)
		var col:Color = row[4]
		if t<.84:
			for j in 17:
				var u := clampf((t-.019*j)/.84,0.,1.)
				_spark(center-Vector3(0,15.*(1.-u)*(1.-.44*u),0),.97-.044*j,Color(col,1.-.05*j))
			continue
		t -= .84
		for j in COUNT:
			var ray := hearts[j] if row[5] else rays[j]
			for k in 5:
				var time := maxf(0.,t-k*.039)
				var strength := (1.-smoothstep(1.04,2.5+.5*cos(13.7*j),time))*(1.-.19*k)
				var pos := center+ray*float(row[3])*(1.-exp(-2.53*time))
				pos.y -= .69*time*time
				var glow := col.lerp(Color.WHITE,.135+.125*cos(time*9.+j))
				_spark(pos,(1.03-.14*k)*(.77+.23*cos(17.*time+j)),Color(glow,strength))
	multimesh.visible_instance_count = used
