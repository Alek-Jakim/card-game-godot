shader_type canvas_item;

uniform float time;
uniform float strength = 0.12;

void fragment() {
    vec2 uv = UV;

    float wave = sin((uv.x + time) * 6.0) * strength;
    uv.y += wave;

    vec4 tex = texture(TEXTURE, uv);

    // Kill anything transparent
    if (tex.a < 0.05) {
        discard;
    }

    COLOR = tex;
}