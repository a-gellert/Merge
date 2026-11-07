components {
  id: "battle_manager"
  component: "/main/entities/battle_manager/battle_manager.script"
}
embedded_components {
  id: "bunch_factory"
  type: "factory"
  data: "prototype: \"/main/entities/bunch_controller/bunch_controller.go\"\n"
  ""
}
embedded_components {
  id: "cell_factory"
  type: "factory"
  data: "prototype: \"/main/entities/grid_cell/grid_cell.go\"\n"
  ""
}
embedded_components {
  id: "effect_factory"
  type: "factory"
  data: "prototype: \"/main/entities/visual_effect/visual_effect.go\"\n"
  ""
}
embedded_components {
  id: "card_factory"
  type: "factory"
  data: "prototype: \"/main/entities/card/card.go\"\n"
  ""
}
embedded_components {
  id: "crate_factory"
  type: "factory"
  data: "prototype: \"/main/entities/crate/crate.go\"\n"
  ""
}
embedded_components {
  id: "badge_factory"
  type: "factory"
  data: "prototype: \"/main/entities/tier_badge/tier_badge.go\"\n"
  ""
}
