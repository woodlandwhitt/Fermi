shader_type spatial;
render_mode cull_disabled;
// Skin that has never seen a light. They are never quite still, and they open towards a sound.
uniform vec3 tint : source_color = vec3(0.50,0.42,0.37); uniform vec4 heard = vec4(0.0,-999.0,0.0,0.0);   // where the last sound was, and how much of it is left
uniform sampler2D skin : source_color, filter_linear_mipmap, repeat_enable;
varying vec3 lp; varying float op;
void vertex(){
	vec3 o = (MODEL_MATRIX*vec4(0.0,0.0,0.0,1.0)).xyz; float id = fract(sin(dot(o,vec3(12.9898,78.233,37.719)))*43758.5453); vec3 to = heard.xyz-o; float near = exp(-dot(to,to)*0.035)*heard.w;
	float tw = smoothstep(0.93,1.0,sin(TIME*(0.5+id)+id*40.0))*0.25; op = clamp(near*1.25-id*0.25,0.0,1.0); float k = op + tw;
	vec3 l = (inverse(mat3(MODEL_MATRIX))*to); l = length(l) > 0.001 ? normalize(l) : vec3(0.0,0.0,1.0); float yw = clamp(l.x,-1.0,1.0)*0.75*op + 0.06*sin(TIME*1.3+id*30.0); float c = cos(yw); float s = sin(yw);
	vec3 v = VERTEX; v.z *= 1.0+0.55*k; v.xy *= 1.0+0.13*k*smoothstep(0.0,0.02,v.z); float h = smoothstep(0.0,0.018,v.z); v = mix(v, vec3(c*v.x+s*v.z, v.y, -s*v.x+c*v.z), h); VERTEX = v; NORMAL = normalize(vec3(c*NORMAL.x+s*NORMAL.z, NORMAL.y, -s*NORMAL.x+c*NORMAL.z)); lp = v*16.0;
}
void fragment(){
	float a = COLOR.r; vec3 t = texture(skin, lp.xy*0.35+0.2).rgb; float g = dot(t,vec3(0.33)); ALBEDO = tint*mix(vec3(0.40,0.22,0.18),vec3(1.0),smoothstep(0.05,0.75,a))*(0.6+0.7*g);
	ROUGHNESS = 0.36; SPECULAR = 0.5; RIM = 0.25; RIM_TINT = 0.6; BACKLIGHT = vec3(0.14,0.035,0.02)*a; if(!FRONT_FACING){ NORMAL = -NORMAL; ALBEDO *= 0.7; }
}
