shader_type spatial;
render_mode cull_back;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float desat = 0.0;
uniform vec2 scale = vec2(0.5);
uniform float rough_mul = 1.0;
uniform float normal_amt = 1.0;
uniform float grime = 0.5;
uniform float spec = 0.35;
uniform float paint = 0.0;
varying vec3 wp;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; }
void fragment(){
	vec2 uv = UV * scale;
	vec3 a = texture(albedo_tex, uv).rgb;
	float big = texture(albedo_tex, uv * 0.13 + 0.37).g;
	a = mix(a, vec3(dot(a, vec3(0.3,0.59,0.11))), desat);
	a *= tint * mix(0.78, 1.18, big);
	float lum = dot(texture(albedo_tex, uv).rgb, vec3(0.33)); a = mix(a, tint * clamp(0.42 + lum * 0.9, 0.0, 1.0) * mix(0.86, 1.06, big), paint);
	float ao = COLOR.r;
	a *= mix(vec3(1.0), mix(vec3(0.30,0.25,0.19), vec3(1.0), smoothstep(0.1,0.85,ao)), grime);
	vec3 arm = texture(arm_tex, uv).rgb;
	ALBEDO = a;
	NORMAL_MAP = texture(normal_tex, uv).rgb; NORMAL_MAP_DEPTH = normal_amt;
	ROUGHNESS = clamp(arm.g * rough_mul, 0.08, 1.0);
	SPECULAR = spec;
	AO = ao * mix(0.6,1.0,arm.r); AO_LIGHT_AFFECT = 0.35;
}
