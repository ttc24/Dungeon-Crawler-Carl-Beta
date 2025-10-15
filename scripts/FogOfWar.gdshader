shader_type canvas_item;

uniform sampler2D fov_tex;

void fragment() {
    float state = texture(fov_tex, UV).r;
    if (state < 0.25) {
        COLOR = vec4(0.0, 0.0, 0.0, 1.0);
    } else if (state < 0.75) {
        COLOR = vec4(0.0, 0.0, 0.0, 0.5);
    } else {
        COLOR = vec4(0.0, 0.0, 0.0, 0.0);
    }
}
