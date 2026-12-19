shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D snow_tex;
uniform float strength = 0.0;
uniform vec4 color : source_color = vec4(0.8,0.8,1.0,1.0);

void fragment() {
	vec4 baseCol = textureLod(screen_texture, SCREEN_UV, 0.0);
	if(strength < 0.1){
		COLOR = baseCol;
	}
	else {
		vec2 screenSize = vec2(textureSize(screen_texture, 0));
		vec2 snowSize = vec2(textureSize(snow_tex, 0));
		vec2 snowAspect = screenSize/snowSize;
		
		vec2 snowUV1 = fract(SCREEN_UV * snowAspect * 10.0 + vec2(-0.2,-1) * TIME);
		vec4 snowCol1 = textureLod(snow_tex, snowUV1, 0.0);
		vec2 snowUV2 = fract(SCREEN_UV * snowAspect * 10.0 + vec2(0.3,-0.8) * TIME);
		vec4 snowCol2 = textureLod(snow_tex, snowUV2, 0.0);
		
		vec4 snowCol = clamp(snowCol1 + snowCol2, 0.0,1.0);
		
		vec2 dist = SCREEN_UV - 0.5;
		float factor = smoothstep(0.0,0.1,dot(dist,dist)-(0.5 - strength*0.5));
		
		baseCol = mix(baseCol, color, strength * 0.5);
		COLOR = mix(baseCol, snowCol, snowCol.a * factor);	
	}
}
