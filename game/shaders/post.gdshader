shader_type canvas_item;
uniform sampler2D scr : hint_screen_texture, filter_linear, repeat_disable; uniform float grain = 0.042; uniform float vig = 0.62; uniform float hush = 0.0; uniform float ca = 0.6; uniform float hurt = 0.0; uniform float bleach = 0.0; uniform float t = 0.0; uniform float drain = 0.22; uniform float sharp = 0.0;
float r(vec2 p){ return fract(sin(dot(p, vec2(12.9898,78.233)))*43758.5453); }
void fragment(){
	vec2 uv = SCREEN_UV; vec2 c = uv-0.5; float d = dot(c,c); float w = hush*0.0035*sin(t*2.3+uv.y*9.0); uv += c*(-hush*0.05*d) + vec2(w,0.0);
	vec2 o = c*d*(ca+hush*3.0+hurt*6.0)*0.012; vec3 k = vec3(texture(scr,uv+o).r, texture(scr,uv).g, texture(scr,uv-o).b);
	if (sharp > 0.0) {   // a phone draws fewer pixels than it shows, and stretches them. This puts the edges back, more where there is room to
		vec2 p = SCREEN_PIXEL_SIZE*1.1; vec3 a = texture(scr,uv+vec2(p.x,0.0)).rgb, b = texture(scr,uv-vec2(p.x,0.0)).rgb, e = texture(scr,uv+vec2(0.0,p.y)).rgb, f = texture(scr,uv-vec2(0.0,p.y)).rgb;
		vec3 lo = min(k,min(min(a,b),min(e,f))), hi = max(k,max(max(a,b),max(e,f))); vec3 wt = -sqrt(clamp(min(lo,1.0-hi)/max(hi,vec3(0.004)),0.0,1.0))*mix(0.10,0.185,sharp);
		k = clamp((k+wt*(a+b+e+f))/(1.0+4.0*wt), 0.0, 1.0);
	}
	float l = dot(k, vec3(0.3,0.59,0.11)); k = mix(k, vec3(l)*vec3(0.86,0.95,1.06), drain+0.6*hush); k = mix(k, k*k*(3.0-2.0*k), 0.18);
	k *= 1.0 - smoothstep(0.12,0.62, d*(1.25+hush*1.5))*vig; k = mix(k, k*vec3(1.2,0.32,0.28), hurt);
	k += (r(uv*vec2(913.0,717.0)+fract(t)*91.0)-0.5)*grain*(1.0+hush*1.8)*(1.0-l*0.6); k += bleach; COLOR = vec4(k,1.0);
}
