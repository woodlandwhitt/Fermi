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
// Bends a normal by a normal map, and gives the plain normal back if anything about the mesh is pinched or broken there.
vec3 bump(vec3 n, vec3 t, vec3 b, vec3 m, float k){ vec2 d = (m.xy*2.0-1.0)*k; vec3 q = n + t*d.x + b*d.y; float l = dot(q,q); return (l > 0.04 && l < 25.0) ? q/sqrt(l) : n; }
vec3 sane(vec3 n, vec3 v){ float l = dot(n,n); return (l > 0.25 && l < 4.0) ? n/sqrt(l) : v; }
void fragment(){
	vec2 uv = UV * scale;
	vec3 t0 = texture(albedo_tex, uv).rgb; vec3 a = t0;
	float big = texture(albedo_tex, uv * 0.13 + 0.37).g;
	a = mix(a, vec3(dot(a, vec3(0.3,0.59,0.11))), desat);
	a *= tint * mix(0.78, 1.18, big);
	float lum = dot(t0, vec3(0.33)); a = mix(a, tint * clamp(0.42 + lum * 0.9, 0.0, 1.0) * mix(0.86, 1.06, big), paint);
	float ao = COLOR.r;
	a *= mix(vec3(1.0), mix(vec3(0.30,0.25,0.19), vec3(1.0), smoothstep(0.1,0.85,ao)), grime);
	vec3 arm = texture(arm_tex, uv).rgb;
	ALBEDO = a;
	NORMAL = bump(sane(NORMAL, VIEW), TANGENT, BINORMAL, texture(normal_tex, uv).rgb, normal_amt);
	ROUGHNESS = clamp(arm.g * rough_mul, 0.12, 1.0);
	SPECULAR = spec;
	AO = ao * mix(0.6,1.0,arm.r); AO_LIGHT_AFFECT = 0.35;
}
// The engine's own highlight divides by the length of (light + view). On a phone that is zero when you look straight at a lamp through a wall,
// and the wall gets a black square in it. This does the same sum, but only for light that lands on the front of the surface.
void light(){
	float nl = dot(NORMAL, LIGHT);
	if(nl > 0.0){
		float k = nl * ATTENUATION; DIFFUSE_LIGHT += LIGHT_COLOR * k * 0.31831;
		vec3 h = LIGHT + VIEW; float hh = dot(h, h);
		if(hh > 0.02){
			h *= inversesqrt(hh); float a2 = ROUGHNESS * ROUGHNESS; a2 *= a2; float n = min(2.0 / a2 - 2.0, 1400.0); float nh = clamp(dot(NORMAL, h), 0.0, 1.0); float lh = clamp(dot(LIGHT, h), 0.05, 1.0);
			float f0 = 0.16 * spec * spec; float f = f0 + (1.0 - f0) * pow(1.0 - lh, 5.0);
			SPECULAR_LIGHT += LIGHT_COLOR * k * SPECULAR_AMOUNT * min((n + 2.0) * 0.15915 * pow(nh, max(n, 0.01)), 400.0) * f * 0.25 / (lh * lh);
		}
	}
}
