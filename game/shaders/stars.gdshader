shader_type canvas_item;
uniform vec2 hole = vec2(0.2,0.4); uniform float rad = 0.0; uniform float t = 0.0; uniform float bright = 1.0; uniform float aspect = 1.78;
float h(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float n(vec2 x){ vec2 i=floor(x),f=fract(x); f=f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	vec2 p = (UV-0.5)*vec2(aspect,1.0); vec3 c = vec3(0.0); p *= 1.0-t*0.0016; float a = t*0.0022; p = mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*p;
	float mw = pow(n(p*3.0+vec2(p.y*2.0,1.0))*0.6+n(p*9.0)*0.4,2.2)*exp(-pow((p.x*0.6+p.y+0.08)*2.6,2.0)); c += mw*vec3(0.10,0.11,0.15);
	for(int i=0;i<4;i++){ float s = 26.0*pow(1.75,float(i)); vec2 q=p*s+float(i)*17.0; vec2 id=floor(q); float r=h(id); vec2 o=vec2(h(id+3.1),h(id+7.7))*0.7+0.15; float m=smoothstep(0.80,1.0,r); float dd=length(fract(q)-o); c += m*m*exp(-dd*dd*(60.0+float(i)*30.0))*(0.75+0.25*sin(t*(2.0+r*4.0)+r*40.0))*mix(vec3(1.0,0.85,0.7),vec3(0.75,0.86,1.0),h(id+1.3))*(1.7-float(i)*0.25); }
	float e = length((UV-hole)*vec2(aspect,1.0)) + (n(UV*7.0+t*0.05)-0.5)*0.10; c *= mix(1.0, smoothstep(rad*0.72, rad*1.05, e), step(0.001,rad)); COLOR = vec4(c*bright,1.0);
}
