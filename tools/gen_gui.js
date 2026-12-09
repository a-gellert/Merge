// Generates main/gui/main.gui (layout source of truth for the HUD).
// usage: node tools/gen_gui.js   (run from the project root)
const fs = require('fs');

const out = [];
const f = n => String(Math.round(Number(n) * 1000) / 1000);
const vec = (name, x, y, z, w) => {
  let s = `  ${name} {\n    x: ${f(x)}\n    y: ${f(y)}\n`;
  if (z !== undefined) s += `    z: ${f(z)}\n`;
  if (w !== undefined) s += `    w: ${f(w)}\n`;
  return s + '  }\n';
};
const C = (hex, a = 1) => {
  const v = parseInt(hex.replace('#', ''), 16);
  return [((v >> 16) & 255) / 255, ((v >> 8) & 255) / 255, (v & 255) / 255, a];
};

const ANCHOR = { top: 'YANCHOR_TOP', bottom: 'YANCHOR_BOTTOM' };

function node(o) {
  let s = 'nodes {\n';
  s += vec('position', o.x || 0, o.y || 0);
  if (o.rot) s += `  rotation {\n    z: ${f(o.rot)}\n  }\n`;
  if (o.scale) s += vec('scale', o.scale, o.scale, 1);
  if (o.w !== undefined) s += vec('size', o.w, o.h);
  const c = o.color || [1, 1, 1, 1];
  s += vec('color', c[0], c[1], c[2]);
  s += `  type: ${o.type}\n`;
  if (o.tex) s += `  texture: "${o.tex}"\n`;
  if (o.text !== undefined) s += `  text: ${JSON.stringify(o.text)}\n  font: "druid_text_bold"\n`;
  s += `  id: "${o.id}"\n`;
  if (o.yanchor) s += `  yanchor: ${ANCHOR[o.yanchor]}\n`;
  if (o.pivot) s += `  pivot: ${o.pivot}\n`;
  if (o.outline) s += vec('outline', o.outline[0], o.outline[1], o.outline[2]);
  if (o.parent) s += `  parent: "${o.parent}"\n`;
  s += '  inherit_alpha: true\n';
  if (o.slice) s += vec('slice9', o.slice, o.slice, o.slice, o.slice);
  if (c[3] !== 1) s += `  alpha: ${f(c[3])}\n`;
  if (o.outline) s += '  outline_alpha: 1.0\n';
  if (o.type === 'TYPE_TEXT') s += '  shadow_alpha: 0.0\n';
  if (o.disabled) s += '  enabled: false\n';
  if (o.size_mode) s += `  size_mode: ${o.size_mode}\n`;
  s += '}\n';
  out.push(s);
}
const box = (id, parent, x, y, w, h, tex, color, extra = {}) =>
  node({ id, parent, x, y, w, h, type: 'TYPE_BOX', tex: tex && (tex.includes('/') ? tex : 'game/' + tex), color, ...extra });
const text = (id, parent, x, y, str, scale, color, extra = {}) =>
  node({ id, parent, x, y, w: extra.w || 200, h: 50, type: 'TYPE_TEXT', text: str, scale, color, outline: C('#171a29'), ...extra });
const pane = (id, parent, x, y, extra = {}) => box(id, parent, x, y, 0, 0, null, [1, 1, 1, 1], { size_mode: 'SIZE_MODE_MANUAL', ...extra });

const INK = C('#171a29');
const WHITE = [1, 1, 1, 1];
const GOLD = C('#ffcf3a');
const BTN_BLUE = C('#3a8dff');
const BTN_MINT = C('#25c98a');
const BTN_ORANGE = C('#ff8a25');
const BTN_PURPLE = C('#9b5cff');
const BTN_GREEN = C('#33d16a');
const PANEL = C('#1d2238', 0.82);

// ---------------- TOP BAR ----------------
pane('top', null, 150, 578, { yanchor: 'top' });
box('coin_pill', 'top', -110, 0, 78, 30, 'panel', PANEL, { slice: 14 });
box('icon_coin', 'coin_pill', -25, 0, 21, 21, 'coin');
text('txt_coins', 'coin_pill', 8, 0, '0', 0.40, WHITE, { w: 140 });

box('level_pill', 'top', 1, 0, 132, 30, 'panel', PANEL, { slice: 14 });
text('txt_level', 'level_pill', -50, 0, '1', 0.36, WHITE, { w: 48 });
for (let i = 1; i <= 10; i++) {
  const x = -33 + (i - 1) * 9.8;
  if (i === 10) box('dot_' + i, 'level_pill', x + 2, 0, 18, 18, 'icon_skull', C('#5d6384'));
  else if (i === 5) box('dot_' + i, 'level_pill', x, 0, 12, 12, 'icon_skull', C('#5d6384'));
  else box('dot_' + i, 'level_pill', x, 0, 8, 8, 'dot', C('#5d6384'));
}

// Talents Button on Top Bar
// Win Streak Pill + Talents Button on Top Bar (no overlap with enemy grid)
box('streak_pill', 'top', 92, 0, 38, 26, 'panel', C('#1d2238', 0.85), { slice: 10, disabled: true });
box('streak_icon', 'streak_pill', -10, 0, 14, 14, 'icon_fire');
text('streak_txt', 'streak_pill', 6, 0, '2', 0.27, GOLD, { w: 30 });
// (streak_icon/txt moved above)
// (moved above)
box('btn_talents', 'top', 132, 0, 30, 30, 'btn', BTN_PURPLE, { slice: 10 });
box('btn_talents_icon', 'btn_talents', 0, 0, 24, 24, 'icon_talent');
box('btn_talents_dot', 'btn_talents', 11, 11, 11, 11, 'dot', C('#ff4d6d'), { disabled: true });

// ---------------- POWER PILL (between fields) ----------------
pane('power', null, 150, 322);
box('power_bg', 'power', 0, 0, 150, 22, 'panel', C('#171a29', 0.72), { slice: 10 });
box('power_icon_p', 'power', -62, 0, 18, 18, 'unit_melee', C('#3a9dff'));
text('txt_power_p', 'power', -50, 0, '0', 0.34, C('#bfe3ff'), { pivot: 'PIVOT_W', w: 140 });
box('power_vs', 'power', 0, 0, 14, 14, 'icon_fight', WHITE);
text('txt_power_e', 'power', 50, 0, '0', 0.34, C('#ffb7ad'), { pivot: 'PIVOT_E', w: 140 });
box('power_icon_e', 'power', 62, 0, 18, 18, 'unit_melee', C('#ff4d52'), { rot: 180 });

// ---------------- BATTLE BAR ----------------
pane('battle_bar', null, 150, 548, { yanchor: 'top', disabled: true });
box('bar_bg', 'battle_bar', 0, 0, 204, 12, 'square', C('#171a29', 0.8));
box('bar_enemy', 'battle_bar', 100, 0, 100, 8, 'square', C('#ff5a4f'), { pivot: 'PIVOT_E' });
box('bar_player', 'battle_bar', -100, 0, 100, 8, 'square', C('#3fa2ff'), { pivot: 'PIVOT_W' });
pane('drum', null, 150, 46, { yanchor: 'bottom', disabled: true });
box('drum_glow', 'drum', 0, 0, 90, 90, 'squad_glow', C('#ffb52e', 0.0));
box('drum_icon', 'drum', 0, 6, 34, 34, 'icon_bolt', WHITE);
box('drum_bar_bg', 'drum', 0, -14, 58, 7, 'square', C('#171a29', 0.85));
box('drum_bar_fill', 'drum', -27, -14, 54, 4, 'square', C('#4ce8ff'), { pivot: 'PIVOT_W' });
text('txt_tap', 'drum', 0, -30, 'TAP!', 0.36, GOLD);

// Optional rewarded second wind: a retry icon + 30% is language-neutral.
pane('revive', null, 150, 136, { yanchor: 'bottom', disabled: true });
box('btn_revive', 'revive', 0, 0, 166, 48, 'btn', BTN_GREEN, { slice: 18 });
box('revive_icon', 'btn_revive', -44, 0, 30, 30, 'icon_retry');
text('revive_pct', 'btn_revive', 10, 0, '30%', 0.38, WHITE, { w: 90 });
box('revive_ad', 'btn_revive', 64, 13, 16, 16, 'icon_ad');
text('revive_timer', 'revive', 0, -32, '3', 0.32, GOLD);

// ---------------- BOTTOM PANEL ----------------
pane('bottom', null, 150, 48, { yanchor: 'bottom' });
function buy_button(id, x, color, icon) {
  box(id, 'bottom', x, 0, 74, 64, 'btn', color, { slice: 22 });
  const iconSize = (icon === 'icon_sword' || icon === 'icon_bow') ? 45 : 36;
  box(id + '_icon', id, 0, 9, iconSize, iconSize, icon, WHITE);
  box(id + '_coin', id, -14, -17, 14, 14, 'coin');
  text(id + '_price', id, 6, -17, '10', 0.34, WHITE, { w: 120 });
  box(id + '_ad', id, -16, -17, 18, 18, 'icon_ad', WHITE, { disabled: true });
  text(id + '_free', id, 8, -17, 'FREE', 0.3, WHITE, { w: 120, disabled: true });
  box(id + '_badge', id, 26, 22, 20, 20, 'tier_badge', WHITE);
  text(id + '_tier', id + '_badge', 0, 0, '1', 0.28, INK, { outline: [1, 1, 1] });
  box(id + '_lucky', id, -24, 21, 18, 18, 'icon_star', GOLD, { disabled: true });
}
buy_button('btn_melee', -106, BTN_BLUE, 'icon_sword');
buy_button('btn_archer', -28, BTN_MINT, 'icon_bow');
box('btn_merge', 'bottom', 42, 0, 56, 56, 'btn', BTN_PURPLE, { slice: 22 });
box('btn_merge_icon', 'btn_merge', 0, 2, 34, 34, 'icon_merge', WHITE);
box('btn_merge_dot', 'btn_merge', 22, 22, 14, 14, 'dot', C('#ff4d6d'));
box('btn_fight', 'bottom', 110, 0, 72, 64, 'btn', BTN_ORANGE, { slice: 22 });
box('btn_fight_icon', 'btn_fight', 0, 4, 44, 44, 'icon_fight', WHITE);

// ---------------- HINTS / TOASTS ----------------
pane('hint', null, 150, 470, { disabled: true });
box('hint_bg', 'hint', 0, 0, 200, 26, 'panel', C('#171a29', 0.75), { slice: 12 });
text('txt_hint', 'hint', 0, 0, '', 0.36, WHITE, { w: 520 });
box('hand', null, 120, 120, 40, 40, 'icon_hand', WHITE, { disabled: true });

pane('banner', null, 150, 420, { disabled: true });
box('banner_bg', 'banner', 0, 0, 300, 54, 'panel', C('#2a0f19', 0.85), { slice: 14 });
box('banner_icon', 'banner', -58, 0, 42, 42, 'icon_skull', C('#ff5a4f'));
text('txt_banner', 'banner', 14, 0, 'BOSS', 0.75, C('#ffd9d4'), { w: 240 });

pane('toast', null, 150, 400, { disabled: true });
box('toast_rays', 'toast', 0, 15, 240, 240, 'rays', C('#ffe08a', 0.85));
box('toast_glow', 'toast', 0, 15, 180, 180, 'squad_glow', GOLD);
box('toast_ring', 'toast', 0, 15, 100, 100, 'squad_ring', WHITE);
box('toast_sword', 'toast', 0, 15, 110, 110, 'unit_sword_1', WHITE);
box('toast_badge', 'toast', 34, -14, 44, 44, 'tier_badge', WHITE);
text('txt_toast_tier', 'toast_badge', 0, 0, '5', 0.58, INK, { outline: [1, 1, 1] });
text('txt_toast', 'toast', 0, -58, 'NEW TIER!', 0.62, GOLD);
box('toast_spark_1', 'toast', -44, 44, 22, 22, 'fx_spark', GOLD);
box('toast_spark_2', 'toast', 44, 48, 18, 18, 'fx_spark', WHITE);
box('toast_spark_3', 'toast', -38, -20, 16, 16, 'fx_spark', GOLD);
box('toast_spark_4', 'toast', 40, -18, 20, 20, 'fx_spark', WHITE);

// ---------------- TALENTS MODAL ----------------
pane('talents_modal', null, 150, 300, { disabled: true });
// Wide enough to cover the whole screen in landscape as well as portrait.
box('talents_dim', 'talents_modal', 0, 0, 1200, 720, 'square', C('#080a14', 0.85));
box('talents_win', 'talents_modal', 0, 5, 268, 386, 'panel', C('#15192b', 0.98), { slice: 16 });
box('talents_border', 'talents_win', 0, 188, 258, 3, 'square', GOLD);

// Modal Header
text('txt_talents_title', 'talents_win', -114, 162, 'TALENTS', 0.44, GOLD, { pivot: 'PIVOT_W', w: 120 });
box('talents_coins_box', 'talents_win', 38, 162, 90, 26, 'panel', C('#0c0f1c', 0.8), { slice: 8 });
box('talents_coin_icon', 'talents_coins_box', -32, 0, 16, 16, 'coin');
text('txt_talents_coins', 'talents_coins_box', 6, 0, '0', 0.35, WHITE, { w: 68 });

box('btn_talents_close', 'talents_win', 114, 162, 32, 32, 'btn', C('#e84258'), { slice: 10 });
text('txt_talents_close', 'btn_talents_close', 0, 0, 'X', 0.44, WHITE);

// 4 Talent Row Cards
const talentsList = [
  { id: 'melee', icon: 'talent_melee', y: 86 },
  { id: 'archer', icon: 'talent_archer', y: 14 },
  { id: 'gold', icon: 'talent_gold', y: -58 },
  { id: 'start', icon: 'talent_start', y: -130 },
];

for (const t of talentsList) {
  const cardId = 't_card_' + t.id;
  box(cardId, 'talents_win', 0, t.y, 252, 68, 'panel', C('#1e243c', 0.95), { slice: 12 });
  box('t_icon_' + t.id, cardId, -92, 0, 48, 48, t.icon);

  text('txt_t_title_' + t.id, cardId, -60, 15, 'Title', 0.36, WHITE, { pivot: 'PIVOT_W', w: 110 });
  text('txt_t_desc_' + t.id, cardId, -60, -12, 'Desc', 0.28, C('#a4b6da'), { pivot: 'PIVOT_W', w: 112 });
  text('txt_t_lv_' + t.id, cardId, 118, 16, 'Lv. 0', 0.30, C('#8ea4d2'), { pivot: 'PIVOT_E', w: 60 });

  const btnId = 'btn_t_buy_' + t.id;
  box(btnId, cardId, 88, -10, 62, 34, 'btn', BTN_GREEN, { slice: 10 });
  box('t_buy_coin_' + t.id, btnId, -16, 0, 14, 14, 'coin');
  text('txt_t_cost_' + t.id, btnId, 7, 0, '40', 0.32, WHITE, { w: 40 });
  text('txt_t_max_' + t.id, btnId, 0, 0, 'MAX', 0.34, C('#c0c8d8'), { disabled: true });
}
// ---------------- GOLDEN CHEST 3-CARD CHOICE MODAL ----------------
pane('chest_modal', null, 150, 300, { disabled: true });
box('chest_dim', 'chest_modal', 0, 0, 1200, 720, 'square', C('#080a14', 0.85));
box('chest_win', 'chest_modal', 0, 8, 286, 232, 'panel', C('#15192b', 0.98), { slice: 16 });
box('chest_border', 'chest_win', 0, 112, 274, 3, 'square', GOLD);
box('chest_icon', 'chest_win', -98, 86, 26, 26, 'icon_chest');
text('txt_chest_title', 'chest_win', 12, 86, 'CHOOSE A CARD', 0.40, GOLD, { w: 220 });

const choiceXs = [-88, 0, 88];
for (let i = 1; i <= 3; i++) {
  const cx = choiceXs[i - 1];
  const cid = 'btn_choice_' + i;
  box(cid, 'chest_win', cx, -16, 82, 148, 'panel', C('#1e243c', 0.96), { slice: 12 });
  box('choice_glow_' + i, cid, 0, 22, 86, 86, 'squad_glow', C('#ffcf3a', 0.45));
  box('choice_icon_' + i, cid, 0, 22, 70, 70, 'cards/card_upgrade', WHITE);
  text('txt_choice_name_' + i, cid, 0, -34, 'Upgrade', 0.30, WHITE, { w: 78 });
  text('txt_choice_desc_' + i, cid, 0, -56, '+1 Tier', 0.25, C('#a4b6da'), { w: 78 });
  box('choice_cover_' + i, cid, 0, 0, 80, 146, 'panel', C('#273056', 0.98), { slice: 12, disabled: true });
  box('choice_cover_icon_' + i, 'choice_cover_' + i, 0, 6, 42, 42, 'icon_star', GOLD);
  text('choice_cover_q_' + i, 'choice_cover_' + i, 0, -40, '?', 0.56, GOLD);
}

// ---------------- FLYING COIN TEMPLATE ----------------
box('coin_fly', null, -100, -100, 18, 18, 'coin', WHITE, { disabled: true });

const header = `script: "/main/gui/main.gui_script"
fonts {
  name: "druid_text_bold"
  font: "/main/assets/fonts/game_font.font"
}
textures {
  name: "game"
  texture: "/main/assets/game.atlas"
}
textures {
  name: "cards"
  texture: "/main/assets/cards.atlas"
}
`;
const footer = `material: "/builtins/materials/gui.material"
adjust_reference: ADJUST_REFERENCE_PARENT
max_nodes: 1024
`;
fs.writeFileSync('main/gui/main.gui', header + out.join('') + footer);
console.log('nodes:', out.length);
