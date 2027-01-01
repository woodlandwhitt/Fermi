shader_type spatial;
uniform sampler2D grass_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D grass_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D leaf_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D leaf_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D road_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D road_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D soil_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D soil_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D mud_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D mud_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D paths : filter_linear, repeat_disable;   // r: metres from the middle of the old track, g: from the footpath. The mesh's v runs the other way, as 1 - z
uniform sampler2D masks : filter_linear, repeat_disable;   // lane, soil, leaves, lawn, every half metre
uniform vec3 tint : source_color = vec3(1.0);
uniform float wet = 0.28;
// Bends a normal by a normal map, and gives the plain normal back if anything about the mesh is pinched or broken there.
vec3 bump(vec3 n, vec3 t, vec3 b, vec3 m, float k){ vec2 d = (m.xy*2.0-1.0)*k; vec3 q = n + t*d.x + b*d.y; float l = dot(q,q); return (l > 0.04 && l < 25.0) ? q/sqrt(l) : n; }
vec3 sane(vec3 n, vec3 v){ float l = dot(n,n); return (l > 0.25 && l < 4.0) ? n/sqrt(l) : v; }
void fragment(){
	vec2 p = UV; vec2 w = vec2(p.x, 1.0 - p.y); vec4 m = (abs(w.x) < 158.0 && w.y > -138.0 && w.y < 178.0) ? texture(masks, (vec2(w.x + 160.0, w.y + 140.0)*2.0 + 0.5)/641.0) : COLOR;
	float n = texture(grass_d, p*0.021).g; float n2 = texture(leaf_d, p*0.09).g;
	vec3 lawn = texture(grass_d, p*0.42).rgb * vec3(0.38,0.74,0.42);
	vec3 dry = texture(grass_d, p*0.37+0.3).rgb; dry = mix(vec3(dot(dry,vec3(0.33))), dry, 0.45) * vec3(0.90,0.86,0.52);
	vec3 col = mix(dry, lawn, clamp(m.a*1.2 - (n-0.35)*1.1, 0.0, 1.0)); vec3 nm = texture(grass_n, p*0.42).rgb; float r = 0.92;
	float l = smoothstep(0.35,0.65, m.b + (n2-0.4)*0.9); col = mix(col, texture(leaf_d,p*0.38).rgb*vec3(0.92,0.8,0.66), l); nm = mix(nm, texture(leaf_n,p*0.38).rgb, l);
	float s = smoothstep(0.3,0.7, m.g + (n2-0.4)*0.6); col = mix(col, texture(soil_d,p*0.33).rgb*vec3(0.62,0.54,0.44), s); nm = mix(nm, texture(soil_n,p*0.33).rgb, s);
	float g = smoothstep(0.35,0.62, m.r + (n2-0.42)*0.7); col = mix(col, mix(vec3(dot(texture(road_d,p*0.4).rgb,vec3(0.33))), texture(road_d,p*0.4).rgb, 0.25)*vec3(0.86,0.86,0.88), g); nm = mix(nm, texture(road_n,p*0.4).rgb, g); r = mix(r, 0.84, g);
	vec2 q = texture(paths, vec2(p.x + 160.5, 141.5 - p.y)/321.0).rg; float mudw = 0.0;
	if(abs(q.x) < 4.5 || abs(q.y) < 1.6){   // two ruts with a leafy crown between them, and a narrow trodden line
		vec3 md = texture(mud_d, p*0.31).rgb; float ra = abs(q.x) + (n2-0.42)*0.55; float rut = smoothstep(0.42,0.12, abs(ra-0.82)); float bed = smoothstep(2.3,1.1, ra)*0.55; float ft = smoothstep(0.52,0.10, abs(q.y) + (n2-0.42)*0.5)*step(1.0-p.y, -31.8)*step(-58.6, 1.0-p.y);
		mudw = clamp(max(max(rut, bed), ft*0.9), 0.0, 1.0)*(1.0-g); col = mix(col, mix(md*vec3(0.80,0.72,0.62), md*vec3(0.40,0.35,0.29), max(rut, ft*0.55)), mudw); nm = mix(nm, texture(mud_n, p*0.31).rgb, mudw); r = mix(r, mix(0.95, 0.62, rut), mudw);
		float wetr = rut*smoothstep(0.50,0.36, n)*wet*2.2; r = mix(r, 0.22, wetr); col *= 1.0-0.35*wetr;
	}
	col *= mix(0.72,1.12, texture(leaf_d, p*0.013).g*1.6);
	float pud = smoothstep(0.62,0.42, n2) * g * wet; r = mix(r, 0.36, pud); col *= 1.0-0.35*pud;
	ALBEDO = col*tint; NORMAL = bump(sane(NORMAL, VIEW), TANGENT, BINORMAL, nm, mix(1.1, 0.1, pud)); ROUGHNESS = r*(1.0-0.25*wet); SPECULAR = mix(0.35, 0.10, g*(1.0-pud));
}

void light(){   // the same guard as the walls: no dividing by the length of (light + view)
	float nl = dot(NORMAL, LIGHT);
	if(nl > 0.0){
		float k = nl * ATTENUATION; DIFFUSE_LIGHT += LIGHT_COLOR * k * 0.31831; vec3 h = LIGHT + VIEW; float hh = dot(h, h);
		if(hh > 0.02){ h *= inversesqrt(hh); float a2 = ROUGHNESS*ROUGHNESS; a2 *= a2; float n = min(2.0/a2 - 2.0, 900.0); SPECULAR_LIGHT += LIGHT_COLOR * k * SPECULAR_AMOUNT * min((n + 2.0)*0.15915*pow(clamp(dot(NORMAL, h), 0.0, 1.0), max(n, 0.01)), 200.0) * 0.006; }
	}
}
