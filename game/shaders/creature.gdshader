shader_type spatial;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap; uniform sampler2D detail_n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D detail_d : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0); uniform vec3 clay : source_color = vec3(0.23,0.21,0.185); uniform float clay_amt = 0.0; uniform float rough = 0.42; uniform float wet = 0.5; uniform float detail = 6.0; uniform float normal_amt = 1.3; uniform float fade = 1.0; uniform float hollow = 0.0;
// Where the eyes and the mouth fall on everybody's skin.
float hole(vec2 uv, vec2 c, vec2 r){ return 1.0 - smoothstep(0.30, 1.0, length((uv-c)/r)); }
// Bends a normal by a normal map, and gives the plain normal back if anything about the mesh is pinched or broken there.
vec3 bump(vec3 n, vec3 t, vec3 b, vec3 m, float k){ vec2 d = (m.xy*2.0-1.0)*k; vec3 q = n + t*d.x + b*d.y; float l = dot(q,q); return (l > 0.04 && l < 25.0) ? q/sqrt(l) : n; }
vec3 sane(vec3 n, vec3 v){ float l = dot(n,n); return (l > 0.25 && l < 4.0) ? n/sqrt(l) : v; }
void fragment(){
	vec3 a = texture(albedo_tex, UV).rgb*tint; vec3 dd = texture(detail_d, UV*detail).rgb; float dg = dot(dd, vec3(0.4,0.4,0.2));
	float m = clay_amt*smoothstep(0.15,0.5, dg+0.18); vec3 mud = clay*(0.45+1.5*dg);
	a = mix(a, mud, m); ALBEDO = a;
	vec3 n = texture(normal_tex, UV).rgb; vec3 n2 = texture(detail_n, UV*detail).rgb; NORMAL = bump(sane(NORMAL, VIEW), TANGENT, BINORMAL, vec3(clamp(n.xy+(n2.xy-0.5)*mix(0.35,1.0,m),0.0,1.0), n.z), normal_amt);
	float w = wet*smoothstep(0.35,0.7, texture(detail_d, UV*detail*0.23+0.4).g+0.2); ROUGHNESS = mix(mix(rough,0.95,m), 0.14, w); SPECULAR = 0.5; RIM = 0.12; RIM_TINT = 0.4;
	if(hollow > 0.0){ float h = max(max(hole(UV, vec2(0.836,0.481), vec2(0.023,0.028)), hole(UV, vec2(0.836,0.552), vec2(0.023,0.028))), hole(UV, vec2(0.911,0.517), vec2(0.022,0.030))); if(UV.x > 0.745 && UV.x < 0.935 && UV.y > 0.855 && UV.y < 0.99) h = 1.0; h *= hollow; ALBEDO *= 1.0 - 0.985*h; SPECULAR *= 1.0 - h; RIM *= 1.0 - h; ROUGHNESS = mix(ROUGHNESS, 1.0, h); }
	if(fade < 0.999){ float h = fract(sin(dot(floor(FRAGCOORD.xy), vec2(12.98,78.2)))*43758.5); if(h > fade) discard; }
}
