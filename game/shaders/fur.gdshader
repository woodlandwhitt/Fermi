shader_type spatial;
// Short fur on an animal that is standing, sitting or lying on a floor. The parts of it that face the floor, close to the floor, are dark.
uniform sampler2D coat : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying float up;
void vertex() { up = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y - NODE_POSITION_WORLD.y; }
void fragment() {
	float down = smoothstep(0.55, -0.25, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y);
	float open_ = mix(1.0, smoothstep(-0.01, 0.085, up), down);
	ALBEDO = texture(coat, UV).rgb * mix(0.16, 1.0, open_);
	ROUGHNESS = 0.85; SPECULAR = 0.3; RIM = 0.07 * open_ * open_; RIM_TINT = 1.0;
	AO = open_; AO_LIGHT_AFFECT = 0.5;
}
