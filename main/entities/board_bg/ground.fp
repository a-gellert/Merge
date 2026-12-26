#version 140

// Recolors the arena art per region: the picture only provides the brush
// strokes, the two halves of the field get their colors from constants.
in mediump vec2 var_texcoord0;

out vec4 out_fragColor;

uniform mediump sampler2D texture_sampler;
uniform fs_uniforms
{
    mediump vec4 ground_player;
    mediump vec4 ground_enemy;
};

// Average brightness of the grass and earth halves of arena_bg.jpg
const mediump float GRASS_LUM = 0.74;
const mediump float EARTH_LUM = 0.235;

void main()
{
    mediump vec3 c = texture(texture_sampler, var_texcoord0.xy).rgb;
    mediump float lum = dot(c, vec3(0.299, 0.587, 0.114));
    mediump float grass = smoothstep(-0.02, 0.05, c.g - c.r);
    mediump vec3 earth_col = ground_enemy.rgb * lum / EARTH_LUM;
    mediump vec3 grass_col = ground_player.rgb * lum / GRASS_LUM;
    out_fragColor = vec4(mix(earth_col, grass_col, grass), 1.0);
}
