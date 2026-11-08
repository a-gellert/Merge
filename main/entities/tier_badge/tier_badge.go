embedded_components {
  id: "sprite"
  type: "sprite"
  data: "default_animation: \"tier_badge\"\n"
  "material: \"/builtins/materials/sprite.material\"\n"
  "textures {\n"
  "  sampler: \"texture_sampler\"\n"
  "  texture: \"/main/assets/game.atlas\"\n"
  "}\n"
  ""
  position {
    x: 0
    y: 0
    z: 0.2
  }
  scale {
    x: 0.31
    y: 0.31
  }
}
embedded_components {
  id: "label"
  type: "label"
  data: "size {\n"
  "  x: 48.0\n"
  "  y: 32.0\n"
  "}\n"
  "color {\n"
  "  x: 0.09\n"
  "  y: 0.1\n"
  "  z: 0.16\n"
  "}\n"
  "outline {\n"
  "  x: 0.09\n"
  "  y: 0.1\n"
  "  z: 0.16\n"
  "}\n"
  "text: \"1\"\n"
  "font: \"/main/assets/fonts/game_font.font\"\n"
  "material: \"/builtins/fonts/label-df.material\"\n"
  ""
  position {
    x: 0
    y: 0
    z: 0.25
  }
  scale {
    x: 0.36
    y: 0.36
  }
}
