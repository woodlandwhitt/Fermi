shader_type spatial;
render_mode specular_disabled;
global uniform float wind; global uniform float wind_t;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(0.7); uniform float depth = 1.5; uniform float sway = 0.0;
// Bends a normal by a normal map, and gives the plain normal back if anything about the mesh is pinched or broken there.
vec3 bump(vec3 n, vec3 t, vec3 b, vec3 m, float k){ vec2 d = (m.xy*2.0-1.0)*k; vec3 q = n + t*d.x + b*d.y; float l = dot(q,q); return (l > 0.04 && l < 25.0) ? q/sqrt(l) : n; }
vec3 sane(vec3 n, vec3 v){ float l = dot(n,n); return (l > 0.25 && l < 4.0) ? n/sqrt(l) : v; }
void fragment(){
	vec3 c = texture(tex, UV).rgb; ALBEDO = c*tint; vec3 n = sane(NORMAL, VIEW); float k = depth*(1.0-smoothstep(0.12,0.4,COLOR.r));
	NORMAL = k > 0.02 ? bump(n, TANGENT, BINORMAL, texture(nrm, UV).rgb, k) : n; ROUGHNESS = 1.0; SPECULAR = 0.0;
}
