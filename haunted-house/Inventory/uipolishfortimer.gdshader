shader_type canvas_item;

uniform float vignette_intensity : hint_range(0.0, 2.0) = 0.6;
uniform float vignette_opacity : hint_range(0.0, 1.0) = 0.7;

void fragment() {
    vec2 uv = UV - vec2(0.5);
    float dist = length(uv);
    float vignette = smoothstep(0.3, 0.85, dist * vignette_intensity * 2.0);
    COLOR = vec4(0.0, 0.0, 0.0, vignette * vignette_opacity);
}
