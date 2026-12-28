shader_type canvas_item;
uniform float edge;
varying float screen_y;
void vertex() {
    screen_y = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).y;
}
void fragment() {
    float wave = 16.0 * sin(SCREEN_UV.x * 8.0) + 9.0 * sin(SCREEN_UV.x * 19.0);
    COLOR.a *= 1.0 - smoothstep(edge-154.0, edge+154.0, screen_y + wave);
}
