shader_type canvas_item;

void fragment() {
    vec4 color = texture(TEXTURE, UV);

    if (color.rgb == vec3(0.0)) {
        COLOR = color;
    } else {
        COLOR = vec4(1.0, 1.0, 1.0, color.a);
    }
}