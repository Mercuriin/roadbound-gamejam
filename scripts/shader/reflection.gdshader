shader_type canvas_item;

/// Where the reflection axis is in **screen space** (0..1).
/// 0 = top of screen, 1 = bottom of screen. Set this to the screen-UV Y of your water surface.
uniform float reflection_line : hint_range(0.0, 1.0) = 0.5;

/// How strong the reflection should be (0..1).
uniform float reflect_strength : hint_range(0.0, 1.0) = 1.0;

/// Small wave distortion parameters (optional)
uniform float wave_amplitude = 0.02;   // vertical distortion magnitude (in screen-UV units)
uniform float wave_frequency = 10.0;   // how many waves across X
uniform float wave_speed = 1.0;        // animation speed

/// Flip horizontally (handy for mirror effects)
uniform bool flip_x = false;
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

void fragment() {
    // screen-space uv (0..1)
    vec2 suv = SCREEN_UV;

    // tiny animated wave offset to deform the reflection (optional)
    float w = sin(suv.x * wave_frequency + TIME * wave_speed) * wave_amplitude;

    // reflect Y around reflection_line:
    // mirrored_y = reflection_line - (suv.y - reflection_line)  ->  2*reflection_line - suv.y
    // include wave offset by adding it before reflection
    float mirrored_y = 2.0 * reflection_line - (suv.y + w);

    vec2 sample_uv = vec2(flip_x ? 1.0 - suv.x : suv.x, mirrored_y);

    // keep inside 0..1 to avoid sampling outside viewport
    sample_uv = clamp(sample_uv, 0.0, 1.0);

    // sample the screen texture
    vec4 reflected = texture(SCREEN_TEXTURE, sample_uv);

    // optional fade: reduce alpha further down the water (makes it look more believable)
    // fade parameter goes from 0 at the surface to 1 at bottom of the rect
    float local_fade = clamp((suv.y - reflection_line) / (1.0 - reflection_line), 0.0, 1.0);
    float fade = 1.0 - smoothstep(0.0, 1.0, local_fade);

    // final color: reflection only (you can mix with TEXTURE/UV if you have a water texture)
    COLOR = vec4(reflected.rgb * reflect_strength * fade, reflected.a * reflect_strength * fade);
}
