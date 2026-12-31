shader_type spatial;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap; uniform sampler2D detail_n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D detail_d : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0); uniform vec3 clay : source_color = vec3(0.23,0.21,0.185); uniform float clay_amt = 0.0; uniform float rough = 0.42; uniform float wet = 0.5; uniform float detail = 6.0; uniform float normal_amt = 1.3; uniform float fade = 1.0;
void fragment(){
	vec3 a = texture(albedo_tex, UV).rgb*tint; vec3 dd = texture(detail_d, UV*detail).rgb; float dg = dot(dd, vec3(0.4,0.4,0.2));
	float m = clay_amt*smoothstep(0.15,0.5, dg+0.18); vec3 mud = clay*(0.45+1.5*dg);
	a = mix(a, mud, m); ALBEDO = a;
	vec3 n = texture(normal_tex, UV).rgb; vec3 n2 = texture(detail_n, UV*detail).rgb; NORMAL_MAP = normalize(vec3((n.xy-0.5)+(n2.xy-0.5)*mix(0.35,1.0,m), n.z))*0.5+0.5; NORMAL_MAP = vec3(clamp(n.xy+(n2.xy-0.5)*mix(0.35,1.0,m),0.0,1.0), n.z); NORMAL_MAP_DEPTH = normal_amt;
	float w = wet*smoothstep(0.35,0.7, texture(detail_d, UV*detail*0.23+0.4).g+0.2); ROUGHNESS = mix(mix(rough,0.95,m), 0.14, w); SPECULAR = 0.5; RIM = 0.12; RIM_TINT = 0.4;
	if(fade < 0.999){ float h = fract(sin(dot(floor(FRAGCOORD.xy), vec2(12.98,78.2)))*43758.5); if(h > fade) discard; }
}
