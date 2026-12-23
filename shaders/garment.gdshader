shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D cloth : source_color, filter_linear_mipmap_anisotropic;
uniform vec4 dye : source_color;
uniform bool armour;
void fragment(){
	vec3 base=texture(cloth,UV).rgb;
	float y=UV.y;
	float chest=smoothstep(.17,.22,y)*(1.-smoothstep(.50,.55,y));
	float metal=max(chest*.7, armour ? smoothstep(.04,.18,base.r-base.b) : 0.);
	float glint=smoothstep(.15,.7,base.r)*metal;
	float weave=sin(UV.x*3400.)*sin(UV.y*3700.);
	vec3 color=base*dye.rgb;
	ALBEDO=color*(1.08+.025*weave);
	ROUGHNESS=mix(.79,.36,metal)-.10*glint;
	METALLIC=metal*.44;
	SPECULAR=.42+.14*metal;
	float edge=pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
	EMISSION=color*.14+vec3(.032,.066,.10)*edge*(.4+.6*max(0.,NORMAL.y));
}
