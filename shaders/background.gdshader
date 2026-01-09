shader_type canvas_item;

uniform vec4 color_a : source_color = vec4(0.12, 0.15, 0.25, 1.0);
uniform vec4 color_b : source_color = vec4(0.25, 0.1, 0.2, 1.0);
uniform float speed = 0.05;

void fragment() {
    float t = TIME * speed;
    vec3 c;

    c.r = 0.5 + 0.5 * sin(t);
    c.g = 0.5 + 0.5 * sin(t + 2.0);
    c.b = 0.5 + 0.5 * sin(t + 4.0);

    COLOR = vec4(c, 1.0);
}