shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, specular_disabled;
uniform sampler2D puff : source_color, filter_linear_mipmap; uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec3 col : source_color = vec3(0.5); uniform float amount = 0.2; uniform float lit = 0.35;
varying float seed;
void vertex(){
	seed = float(INSTANCE_ID); vec3 s = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), 1.0); float r = seed*1.7 + TIME*0.02*(mod(seed,2.0)*2.0-1.0); mat2 R = mat2(vec2(cos(r),sin(r)),vec2(-sin(r),cos(r)));
	vec2 q = R*VERTEX.xy; vec4 c = VIEW_MATRIX*MODEL_MATRIX*vec4(0.0,0.0,0.0,1.0); POSITION = PROJECTION_MATRIX*(c+vec4(q*s.xy,0.0,0.0)); VERTEX = c.xyz+vec3(q*s.xy,0.0); NORMAL = vec3(0.0,0.0,1.0);
}
void fragment(){
	float z = texture(depth_tex, SCREEN_UV).r; vec4 v = INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.0-1.0, z, 1.0); float dz = VERTEX.z - v.z/v.w;
	float a = texture(puff, UV).a*amount*smoothstep(0.0,1.6,dz)*smoothstep(0.5,2.6,-VERTEX.z); ALBEDO = col; ALPHA = a; ROUGHNESS = 1.0;
}
void light(){ DIFFUSE_LIGHT += LIGHT_COLOR*ATTENUATION*lit; }
