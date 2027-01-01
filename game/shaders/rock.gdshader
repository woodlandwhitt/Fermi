shader_type spatial;
render_mode specular_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D moss : source_color, filter_linear_mipmap, repeat_enable; uniform vec3 tint : source_color = vec3(1.0); uniform float scale = 0.7; uniform float mossy = 0.55;
varying vec3 wp; varying vec3 wn;
void vertex(){ wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn = (MODEL_MATRIX*vec4(NORMAL,0.0)).xyz; }
void fragment(){   // pale limestone, moss where the rain sits
	vec3 n = wn/max(length(wn), 0.001); vec3 w = abs(n)*abs(n); w /= max(w.x+w.y+w.z, 0.001); vec3 p = wp*scale;
	vec3 c = texture(tex, p.zy).rgb*w.x + texture(tex, p.xz).rgb*w.y + texture(tex, p.xy).rgb*w.z; c = mix(vec3(dot(c, vec3(0.33))), c, 0.45)*tint;
	float k = smoothstep(0.35, 0.85, n.y + (c.g-0.35)*1.4)*mossy; ALBEDO = mix(c, texture(moss, p.xz*1.3).rgb*vec3(0.55,0.62,0.38), k); ROUGHNESS = 1.0; SPECULAR = 0.0;
}
