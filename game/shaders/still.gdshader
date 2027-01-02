shader_type spatial;
render_mode cull_disabled, depth_draw_never;
// Black water with nothing moving it but sound. Each ring is a place, when it began, and how hard.
uniform vec4 ring[6]; uniform float clock = 0.0; uniform float clear = 0.30; uniform vec3 deep : source_color = vec3(0.004,0.006,0.006); uniform float drift = 0.02;
varying vec3 wp;
void vertex(){ wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	vec2 d = vec2(0.0);
	for(int i = 0; i < 6; i++){ float t = clock-ring[i].z; if(ring[i].w <= 0.0 || t < 0.0 || t > 9.0) continue; vec2 v = wp.xz-ring[i].xy; float r = length(v)+0.001; float x = r-t*1.15; float e = exp(-x*x*1.6)*exp(-t*0.42)*ring[i].w; d += v/r*cos(x*15.0)*e; }
	d += drift*vec2(sin(wp.x*3.1+wp.z*1.7+clock*0.6),cos(wp.z*2.7-wp.x*1.3+clock*0.5));
	vec3 n = normalize(vec3(d.x*0.55,1.0,d.y*0.55)); NORMAL = normalize((VIEW_MATRIX*vec4(n,0.0)).xyz); float f = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.0);
	ALBEDO = deep; ROUGHNESS = 0.06; SPECULAR = 0.75; ALPHA = clamp(mix(1.0-clear,0.97,f)+0.25*length(d),0.0,0.98);
}
