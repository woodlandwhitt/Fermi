shader_type spatial;
render_mode cull_disabled, specular_disabled;
global uniform float wind; global uniform float wind_t;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float sway = 0.35; uniform float flutter = 0.03; uniform float cut = 0.42; uniform float back = 0.3; uniform bool solid = false;
void vertex(){
	vec3 w = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; float a = COLOR.r;
	float g = wind*(0.6+0.4*sin(wind_t*1.3+w.x*0.13+w.z*0.09)); float ph = wind_t*2.1 + w.x*0.4 + w.z*0.31;
	vec3 d = vec3(0.86,0.0,0.5)*(g*sway*a*a) + vec3(sin(ph*3.1+VERTEX.y*5.0), cos(ph*2.7+VERTEX.x*6.0)*0.5, cos(ph*3.7+VERTEX.z*4.0))*flutter*a*(0.15+g);
	VERTEX += (inverse(MODEL_MATRIX)*vec4(d,0.0)).xyz;
}
void fragment(){
	vec4 t = solid ? vec4(1.0) : texture(tex, UV); ALBEDO = t.rgb*tint; if(t.a < cut) discard; float l = dot(NORMAL, NORMAL); vec3 n = (l > 0.25 && l < 4.0) ? NORMAL : VIEW; n = mix(n, VIEW, 0.45); float q = dot(n, n); NORMAL = q > 0.005 ? n/sqrt(q) : VIEW; ROUGHNESS = 1.0; SPECULAR = 0.0; BACKLIGHT = t.rgb*tint*back;
}
