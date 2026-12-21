shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
float hash(vec2 x){return fract(sin(dot(x,vec2(127.1,311.7)))*43758.5453);}
float grain(vec2 v){
	vec2 i=floor(v);
	vec2 f=smoothstep(vec2(0.),vec2(1.),fract(v));
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void vertex(){p=VERTEX;}
void fragment(){
	vec2 uv=vec2(p.x+p.y,p.z+p.y);
	float g=grain(uv*vec2(43.,3.4))+0.4*grain(uv*vec2(132.,19.));
	float puddle=smoothstep(.32,.74,grain(uv*1.33));
	vec3 col=COLOR.rgb;
	ALBEDO=col*(.53+g*.65);
	ROUGHNESS=mix(.52,.16,puddle);
	SPECULAR=.64;
	if(col.r>.85 && col.g>.30 && col.b<.42){EMISSION=vec3(1.,.33,.048)*.87;}
}
