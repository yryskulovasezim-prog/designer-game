shader_type spatial;
render_mode diffuse_toon;

// Cartoon / cel shading used for every surface in the game.
uniform vec4 albedo : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform sampler2D tex : source_color, hint_default_white;
uniform vec2 uv_scale = vec2(1.0, 1.0);

void fragment() {
	vec3 t = texture(tex, UV * uv_scale).rgb;
	ALBEDO = albedo.rgb * t;
	ROUGHNESS = 0.85;
	METALLIC = 0.0;
	SPECULAR = 0.15;
}