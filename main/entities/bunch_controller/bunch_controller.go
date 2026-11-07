components {
  id: "bunch_controller"
  component: "/main/entities/bunch_controller/bunch_controller.script"
}
embedded_components {
  id: "melee_factory"
  type: "factory"
  data: "prototype: \"/main/entities/melee/melee.go\"\n"
  ""
}
embedded_components {
  id: "archer_factory"
  type: "factory"
  data: "prototype: \"/main/entities/archer/archer.go\"\n"
  ""
}
embedded_components {
  id: "sword_factory"
  type: "factory"
  data: "prototype: \"/main/entities/sword/sword.go\"\n"
  ""
}
embedded_components {
  id: "bow_factory"
  type: "factory"
  data: "prototype: \"/main/entities/bow/bow.go\"\n"
  ""
}
embedded_components {
  id: "shadow"
  type: "sprite"
  data: "default_animation: \"squad_glow\"\n"
  "material: \"/builtins/materials/sprite.material\"\n"
  "textures {\n"
  "  sampler: \"texture_sampler\"\n"
  "  texture: \"/main/assets/game.atlas\"\n"
  "}\n"
  ""
  position {
    x: 0
    y: -3
    z: -0.06
  }
  scale {
    x: 0.95
    y: 0.75
  }
}
embedded_components {
  id: "base_ring"
  type: "sprite"
  data: "default_animation: \"squad_ring\"\n"
  "material: \"/builtins/materials/sprite.material\"\n"
  "textures {\n"
  "  sampler: \"texture_sampler\"\n"
  "  texture: \"/main/assets/game.atlas\"\n"
  "}\n"
  ""
  position {
    x: 0
    y: 0
    z: -0.05
  }
  scale {
    x: 0.92
    y: 0.92
  }
}
embedded_components {
  id: "buff_ring"
  type: "sprite"
  data: "default_animation: \"fx_ring\"\n"
  "material: \"/builtins/materials/sprite.material\"\n"
  "textures {\n"
  "  sampler: \"texture_sampler\"\n"
  "  texture: \"/main/assets/game.atlas\"\n"
  "}\n"
  ""
  position {
    x: 0
    y: 0
    z: 0.12
  }
  scale {
    x: 1.1
    y: 1.1
  }
}
embedded_components {
  id: "crown"
  type: "sprite"
  data: "default_animation: \"icon_crown\"\n"
  "material: \"/builtins/materials/sprite.material\"\n"
  "textures {\n"
  "  sampler: \"texture_sampler\"\n"
  "  texture: \"/main/assets/game.atlas\"\n"
  "}\n"
  ""
  position {
    x: 24
    y: 20
    z: 0.3
  }
  scale {
    x: 0.17
    y: 0.17
  }
}
