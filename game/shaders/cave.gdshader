shader_type spatial;
// Limestone. Pale rock with the beds showing, darker where water has run down it, and wet enough to answer a light.
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D bed : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D bedn : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(0.80,0.77,0.72); uniform float scale = 0.55; uniform float wetness = 1.0; uniform float body = 0.0; uniform float depth = 1.0;
varying vec3 wp; varying vec3 wn;
void vertex(){ wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn = (MODEL_MATRIX*vec4(NORMAL,0.0)).xyz; }
vec3 tri(sampler2D t, vec3 p, vec3 w){ return texture(t,p.zy).rgb*w.x + texture(t,p.xz).rgb*w.y + texture(t,p.xy).rgb*w.z; }
void fragment(){
	float ln = length(wn); vec3 n = ln > 0.001 ? wn/ln : vec3(0.0,1.0,0.0); vec3 w = abs(n); w = w*w*w; w /= max(w.x+w.y+w.z,0.001); vec3 p = wp*scale; float ao = COLOR.r;
	vec3 a = tri(tex,p,w); float al = dot(a,vec3(0.33)); vec3 b = tri(bed,wp*0.17,w); float bl = dot(b,vec3(0.33));
	vec3 c = mix(vec3(al),a,0.55)*mix(1.0,0.45+1.25*bl,0.8*(1.0-body));
	float run = texture(tex,vec2((wp.x+wp.z*0.7)*0.42,wp.y*0.045)).g; float fl = smoothstep(0.55,0.9,n.y); float side = 1.0-abs(n.y);
	float stain = smoothstep(0.50,0.30,run)*side; c *= mix(vec3(1.0),vec3(0.62,0.50,0.40),stain*0.75); c = mix(c,c*vec3(0.58,0.52,0.45),fl*0.55*(1.0-body));
	ALBEDO = c*tint*mix(0.22,1.0,ao);
	vec3 tx = (texture(nrm,p.zy).xyz*2.0-1.0); vec3 ty = (texture(nrm,p.xz).xyz*2.0-1.0); vec3 tz = (texture(nrm,p.xy).xyz*2.0-1.0); vec3 bx = (texture(bedn,wp.zy*0.17).xyz*2.0-1.0)*(1.0-body); vec3 bz = (texture(bedn,wp.xy*0.17).xyz*2.0-1.0)*(1.0-body);
	vec3 d = vec3(0.0,tx.y+bx.y*0.8,tx.x+bx.x*0.8)*w.x + vec3(ty.x,0.0,-ty.y)*w.y + vec3(tz.x+bz.x*0.8,tz.y+bz.y*0.8,0.0)*w.z; vec3 q = n + d*depth; float ql = dot(q,q); q = ql > 0.04 ? q/sqrt(ql) : n;
	NORMAL = normalize((VIEW_MATRIX*vec4(q,0.0)).xyz);
	float wet = wetness*clamp(smoothstep(0.38,0.62,1.0-al+0.25*side)*0.7 + stain + fl*smoothstep(0.62,0.42,al),0.0,1.0);
	ROUGHNESS = mix(0.88,0.36,wet); SPECULAR = mix(0.22,0.50,wet)*ao; AO = ao; AO_LIGHT_AFFECT = 0.35;
}
