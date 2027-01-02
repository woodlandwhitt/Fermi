shader_type spatial;
render_mode cull_disabled, shadows_disabled, specular_disabled;
global uniform float wind; global uniform float wind_t;
uniform vec3 base_c : source_color = vec3(0.21,0.27,0.12); uniform vec3 tip_c : source_color = vec3(0.37,0.48,0.24); uniform vec3 dry_c : source_color = vec3(0.44,0.37,0.21);
uniform float sway = 0.12; uniform float far = 26.0; uniform float dry = 0.3; uniform vec3 push = vec3(0.0,-99.0,0.0);
varying vec3 c;
void vertex(){
	vec3 o = MODEL_MATRIX[3].xyz; vec3 w = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; float u = COLOR.r; float d = distance(o.xz, CAMERA_POSITION_WORLD.xz);
	float k = smoothstep(far, far*0.72, d); VERTEX.xz *= 1.0 + 0.75*smoothstep(8.0, far*0.8, d); VERTEX *= k;
	float g = wind*(0.55+0.45*sin(wind_t*1.6 + o.x*0.35 + o.z*0.22)); vec3 q = vec3(0.86,0.0,0.5)*(g + 0.12*sin(wind_t*3.0+o.x*2.0+o.z*1.7)*(0.3+wind))*sway*u*u;
	vec2 pd = w.xz - push.xz; float pl = length(pd); q += vec3(pd.x,-0.35,pd.y)/max(pl,0.05)*smoothstep(0.65,0.1,pl)*u*0.32;
	VERTEX += (inverse(MODEL_MATRIX)*vec4(q*k,0.0)).xyz;
	float h = fract(sin(dot(o.xz,vec2(12.98,78.23)))*43758.5); c = mix(base_c, mix(tip_c, dry_c, step(COLOR.g, dry + (h-0.5)*0.4)), pow(u,0.8)*0.9+0.1)*(0.75+0.5*h);
	NORMAL = normalize(mix(NORMAL, (inverse(MODEL_MATRIX)*vec4(0.0,1.0,0.0,0.0)).xyz, 0.85));
}
void fragment(){ ALBEDO = c; ROUGHNESS = 1.0; SPECULAR = 0.0; BACKLIGHT = c*0.4; }
