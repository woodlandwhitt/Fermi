shader_type spatial;
uniform sampler2D grass_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D grass_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D leaf_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D leaf_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D road_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D road_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D soil_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D soil_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float wet = 0.28;
void fragment(){
	vec4 m = COLOR; vec2 p = UV;
	float n = texture(grass_d, p*0.021).g; float n2 = texture(leaf_d, p*0.09).g;
	vec3 lawn = texture(grass_d, p*0.42).rgb * vec3(0.38,0.74,0.42);
	vec3 dry = texture(grass_d, p*0.37+0.3).rgb; dry = mix(vec3(dot(dry,vec3(0.33))), dry, 0.45) * vec3(0.90,0.86,0.52);
	vec3 col = mix(dry, lawn, clamp(m.a*1.2 - (n-0.35)*1.1, 0.0, 1.0)); vec3 nm = texture(grass_n, p*0.42).rgb; float r = 0.92;
	float l = smoothstep(0.35,0.65, m.b + (n2-0.4)*0.9); col = mix(col, texture(leaf_d,p*0.38).rgb*vec3(0.92,0.8,0.66), l); nm = mix(nm, texture(leaf_n,p*0.38).rgb, l);
	float s = smoothstep(0.3,0.7, m.g + (n2-0.4)*0.6); col = mix(col, texture(soil_d,p*0.33).rgb*vec3(0.62,0.54,0.44), s); nm = mix(nm, texture(soil_n,p*0.33).rgb, s);
	float g = smoothstep(0.35,0.62, m.r + (n2-0.42)*0.7); col = mix(col, mix(vec3(dot(texture(road_d,p*0.4).rgb,vec3(0.33))), texture(road_d,p*0.4).rgb, 0.25)*vec3(0.86,0.86,0.88), g); nm = mix(nm, texture(road_n,p*0.4).rgb, g); r = mix(r, 0.84, g);
	col *= mix(0.72,1.12, texture(leaf_d, p*0.013).g*1.6);
	float pud = smoothstep(0.62,0.42, n2) * g * wet; r = mix(r, 0.36, pud); col *= 1.0-0.35*pud;
	ALBEDO = col*tint; NORMAL_MAP = nm; NORMAL_MAP_DEPTH = mix(1.1, 0.1, pud); ROUGHNESS = r*(1.0-0.25*wet); SPECULAR = mix(0.35, 0.10, g*(1.0-pud));
}
