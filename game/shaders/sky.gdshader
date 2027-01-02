shader_type sky;
uniform vec3 top : source_color = vec3(0.01,0.014,0.03); uniform vec3 hor : source_color = vec3(0.05,0.06,0.08); uniform float stars = 1.0; uniform float clouds = 0.5; uniform vec3 moon_dir = vec3(0.4,0.6,-0.7); uniform float moon = 1.0; uniform float sun_glow = 0.0; uniform vec3 patch_dir = vec3(0.0,1.0,0.0); uniform float patch_r = 0.0; uniform float lid = 0.0; uniform vec3 lid_dir = vec3(1.0,0.0,0.0);
float h(vec3 p){ p = fract(p*0.3183099+0.1); p *= 17.0; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float n(vec3 x){ vec3 i=floor(x); vec3 f=fract(x); f=f*f*(3.0-2.0*f); return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z); }
void sky(){
	vec3 d = EYEDIR; float y = max(d.y,0.0); vec3 c = mix(hor, top, pow(y,0.45));
	vec2 q = d.xz/(y+0.18); float cl = n(vec3(q*1.1+TIME*0.006,1.0))*0.55+n(vec3(q*2.7+TIME*0.011,4.0))*0.3+n(vec3(q*6.1,9.0))*0.15; cl = smoothstep(1.0-clouds, 1.35-clouds*0.6, cl)*smoothstep(0.0,0.25,y);
	vec3 md = normalize(moon_dir); float m = dot(d,md);
	if(stars>0.0){ vec3 s = d*140.0; vec3 id = floor(s); float r = h(id); float st = smoothstep(0.985,1.0,r)*smoothstep(0.5,0.1,length(fract(s)-0.5)); float out_ = smoothstep(cos(patch_r), cos(patch_r*0.8), dot(d, normalize(patch_dir)))*step(0.001,patch_r); c += st*stars*(1.0-cl)*(1.0-out_)*(0.4+0.8*h(id+7.0))*vec3(0.85,0.92,1.0); }
	c = mix(c, hor*1.7+vec3(0.10,0.12,0.15)*moon*pow(max(m,0.0),6.0), cl*0.85);
	c += moon*(smoothstep(0.99955,0.99975,m)*vec3(1.0,0.96,0.88)*(0.75+0.25*n(d*90.0)) + vec3(0.32,0.37,0.45)*pow(max(m,0.0),340.0)*0.6 + vec3(0.10,0.12,0.16)*pow(max(m,0.0),24.0)*0.5);
	c += sun_glow*vec3(1.0,0.86,0.66)*(pow(max(m,0.0),14.0)*0.6+pow(max(m,0.0),300.0)*2.0);
	if(lid>0.0){ float e = dot(normalize(vec3(d.x,d.y*0.55,d.z)), normalize(lid_dir)); float k = mix(1.22,-1.25,lid); c *= 1.0-smoothstep(k-0.035, k+0.035, e+0.030*n(d*5.0)+0.008*n(d*21.0)); }
	COLOR = c;
}
