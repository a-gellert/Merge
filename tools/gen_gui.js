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

// Text between pictures breaks sprite batches. HUD texts go to their own layer above
// the HUD pictures; everything that covers the HUD (from the hint on) is in 'over'.
// Children without a layer inherit it from the parent.
let overlay = false;
const layerOf = o => overlay ? (o.parent ? null : 'over') : (o.type === 'TYPE_TEXT' ? 'hud_text' : null);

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
  if (o.wrap) s += '  line_break: true\n';
  if (o.parent) s += `  parent: "${o.parent}"\n`;
  if (layerOf(o)) s += `  layer: "${layerOf(o)}"\n`;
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
  node({ id, parent, x, y, w: extra.w || 200, h: extra.h || 50, type: 'TYPE_TEXT', text: str, scale, color, outline: C('#171a29'), ...extra });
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
text('txt_talents_btn', 'btn_talents', 0, -21, 'UPGRADE', 0.22, GOLD, { w: 60 });
box('btn_talents_icon', 'btn_talents', 0, 0, 24, 24, 'icon_talent');
box('btn_talents_dot', 'btn_talents', 11, 11, 11, 11, 'dot', C('#ff4d6d'), { disabled: true });

// ---------------- SIDE BUTTONS (map, daily, skins) ----------------
// Hidden during the first levels; main.gui_script moves them next to the top
// bar in landscape, where the field takes the place under it.
function side_button(id, x, y, color, icon, label) {
  box(id, null, x, y, 32, 32, 'panel', color, { slice: 13, yanchor: 'top', disabled: true });
  box(id + '_icon', id, 0, 1, 25, 25, icon);
  text(id + '_txt', id, 0, -21, label, 0.22, WHITE, { w: 60 });
  box(id + '_dot', id, 12, 12, 11, 11, 'dot', C('#ff4d6d'), { disabled: true });
}
side_button('btn_map', 19, 535, C('#2f7fe0'), 'icon_map', 'MAP');
side_button('btn_daily', 19, 487, C('#25a87a'), 'icon_star', 'DAILY');
side_button('btn_skins', 281, 520, C('#c24fd6'), 'icon_skin', 'SKINS');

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
const GAIN = C('#b6ff9e'); // "+N power" on everything that makes the army stronger
function buy_button(id, x, color, icon) {
  box(id, 'bottom', x, 0, 57, 72, 'btn', color, { slice: 20 });
  box(id + '_icon', id, 0, 16, 36, 36, icon, WHITE);
  text(id + '_gain', id, 0, -8, '+34', 0.27, GAIN, { w: 170 });
  box(id + '_coin', id, -15, -22, 13, 13, 'coin');
  text(id + '_price', id, 5, -22, '10', 0.31, WHITE, { w: 110 });
  box(id + '_ad', id, -16, -22, 15, 15, 'icon_ad', WHITE, { disabled: true });
  text(id + '_free', id, 7, -22, 'FREE', 0.27, WHITE, { w: 110, disabled: true });
  box(id + '_badge', id, 20, 28, 18, 18, 'tier_badge', WHITE);
  text(id + '_tier', id + '_badge', 0, 0, '1', 0.26, INK, { outline: [1, 1, 1] });
  box(id + '_lucky', id, -19, 27, 16, 16, 'icon_star', GOLD, { disabled: true });
}
buy_button('btn_melee', -119.5, BTN_BLUE, 'icon_sword');
buy_button('btn_archer', -60, BTN_MINT, 'icon_bow');
buy_button('btn_guard', -0.5, C('#7a70ff'), 'icon_shield');
box('btn_guard_lock', 'btn_guard', 0, 6, 34, 34, 'icon_lock', WHITE, { disabled: true });
text('btn_guard_lv', 'btn_guard', 0, -19, 'Lv. 6', 0.3, WHITE, { w: 170, disabled: true });
box('btn_merge', 'bottom', 54, 0, 48, 72, 'btn', BTN_PURPLE, { slice: 20 });
box('btn_merge_icon', 'btn_merge', 0, 17, 30, 30, 'icon_merge', WHITE);
text('btn_merge_gain', 'btn_merge', 0, -7, '+34', 0.27, GAIN, { w: 150 });
text('btn_merge_txt', 'btn_merge', 0, -22, 'MERGE', 0.27, WHITE, { w: 150 });
box('btn_merge_dot', 'btn_merge', 19, 30, 13, 13, 'dot', C('#ff4d6d'));
box('btn_fight', 'bottom', 114.5, 0, 66, 72, 'btn', BTN_ORANGE, { slice: 20 });
box('btn_fight_icon', 'btn_fight', 0, 4, 46, 46, 'icon_fight', WHITE);

// ---------------- HINTS / TOASTS ----------------
overlay = true;
pane('hint', null, 150, 470, { disabled: true });
box('hint_bg', 'hint', 0, 0, 200, 26, 'panel', C('#171a29', 0.75), { slice: 12 });
text('txt_hint', 'hint', 0, 0, '', 0.36, WHITE, { w: 520 });
box('hand', null, 120, 120, 40, 40, 'icon_hand', WHITE, { disabled: true });

// One-time tips: new unit, new enemy and how to answer it. Never blocks input.
pane('tip', null, 150, 505, { disabled: true });
box('tip_bg', 'tip', 0, 0, 218, 58, 'panel', C('#171a29', 0.93), { slice: 14 });
box('tip_line', 'tip', -106, 0, 3, 40, 'square', GOLD);
box('tip_icon', 'tip', -82, 0, 36, 36, 'icon_shield', WHITE);
text('txt_tip', 'tip', 21, 0, '', 0.31, WHITE, { w: 640, h: 130, wrap: true });

// Skin offer after a chapter boss: sits over the enemy field, the army stays usable
pane('offer', null, 150, 425, { disabled: true });
box('offer_bg', 'offer', 0, 0, 256, 104, 'panel', C('#1b1430', 0.96), { slice: 16 });
box('offer_glow', 'offer', -70, 8, 130, 110, 'squad_glow', C('#c24fd6', 0.55));
box('offer_a', 'offer', -98, 6, 40, 40, 'unit_archer', WHITE);
box('offer_g', 'offer', -44, 6, 40, 40, 'unit_guard', WHITE);
box('offer_m', 'offer', -71, 0, 50, 50, 'unit_melee', WHITE);
text('txt_offer_title', 'offer', 44, 32, 'BOSS TROPHY', 0.34, GOLD, { w: 330 });
text('txt_offer_name', 'offer', 44, 12, 'Vikings', 0.36, WHITE, { w: 330 });
box('btn_offer_get', 'offer', 44, -22, 108, 36, 'panel', BTN_GREEN, { slice: 14 });
box('offer_ad', 'btn_offer_get', -34, 1, 20, 20, 'icon_ad');
text('txt_offer_get', 'btn_offer_get', 12, 1, 'GET', 0.36, WHITE, { w: 170 });
box('btn_offer_close', 'offer', 118, 42, 28, 28, 'panel', C('#4a4468'), { slice: 12 });
text('txt_offer_close', 'btn_offer_close', 0, 0, 'X', 0.36, WHITE);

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
  text('txt_t_desc_' + t.id, cardId, -60, -3, 'Desc', 0.26, C('#a4b6da'), { pivot: 'PIVOT_W', w: 112 });
  text('txt_t_gain_' + t.id, cardId, -60, -20, '100 > 106', 0.29, GAIN, { pivot: 'PIVOT_W', w: 380 });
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

// ---------------- MODALS: shared window ----------------
function modal(id, height, border) {
  pane(id + '_modal', null, 150, 300, { disabled: true });
  box(id + '_dim', id + '_modal', 0, 0, 1200, 720, 'square', C('#080a14', 0.85));
  box(id + '_win', id + '_modal', 0, 5, 276, height, 'panel', C('#15192b', 0.98), { slice: 16 });
  box(id + '_border', id + '_win', 0, height / 2 - 5, 264, 3, 'square', border);
  text('txt_' + id + '_title', id + '_win', -122, height / 2 - 30, 'TITLE', 0.44, border, { pivot: 'PIVOT_W', w: 460 });
  box('btn_' + id + '_close', id + '_win', 118, height / 2 - 30, 32, 32, 'panel', C('#e84258'), { slice: 13 });
  text('txt_' + id + '_close', 'btn_' + id + '_close', 0, 0, 'X', 0.44, WHITE);
}

// ---------------- CAMPAIGN MAP: one world = 6 regions of 5 levels ----------------
modal('map', 424, C('#6db7ff'));
box('btn_map_prev', 'map_win', 40, 182, 30, 30, 'panel', C('#2f7fe0'), { slice: 13 });
box('map_prev_icon', 'btn_map_prev', 0, 0, 16, 16, 'icon_play', WHITE, { rot: 180 });
box('btn_map_next', 'map_win', 76, 182, 30, 30, 'panel', C('#2f7fe0'), { slice: 13 });
box('map_next_icon', 'btn_map_next', 0, 0, 16, 16, 'icon_play', WHITE);
for (let i = 1; i <= 6; i++) {
  const id = 'map_r' + i, y = 130 - (i - 1) * 58;
  if (i < 6) box(id + '_path', 'map_win', -98, y - 29, 5, 24, 'square', C('#39415f'));
  box(id, 'map_win', 0, y, 258, 53, 'panel', C('#1e243c', 0.95), { slice: 12 });
  box(id + '_icon', id, -98, 1, 40, 40, 'prop_bush');
  text(id + '_name', id, -72, 10, 'Meadow', 0.36, WHITE, { pivot: 'PIVOT_W', w: 300 });
  text(id + '_levels', id, -72, -11, '1-5', 0.30, C('#a4b6da'), { pivot: 'PIVOT_W', w: 120 });
  for (let k = 1; k <= 4; k++) box(id + '_pip' + k, id, -20 + (k - 1) * 11, -11, 7, 7, 'dot', C('#5d6384'));
  box(id + '_new1', id, 26, 9, 21, 21, 'unit_guard', WHITE, { disabled: true });
  box(id + '_new2', id, 48, 9, 21, 21, 'unit_flyer', WHITE, { disabled: true });
  box(id + '_boss', id, 76, 1, 44, 44, 'unit_boss_1', WHITE);
  box(id + '_state', id, 110, 1, 24, 24, 'icon_lock', WHITE);
}

// ---------------- SKINS ----------------
modal('skins', 424, C('#ee8bff'));
for (let i = 1; i <= 6; i++) {
  const id = 'skin_' + i;
  const x = i % 2 ? -66 : 66, y = 112 - Math.floor((i - 1) / 2) * 116;
  box(id, 'skins_win', x, y, 126, 110, 'panel', C('#1e243c', 0.95), { slice: 12 });
  box(id + '_glow', id, 0, 22, 120, 70, 'squad_glow', C('#ee8bff', 0.3));
  box(id + '_a', id, -36, 20, 36, 36, 'unit_archer', WHITE);
  box(id + '_g', id, 36, 20, 36, 36, 'unit_guard', WHITE);
  box(id + '_m', id, 0, 22, 44, 44, 'unit_melee', WHITE);
  text(id + '_name', id, 0, -11, 'Vikings', 0.32, WHITE, { w: 340 });
  box('btn_' + id, id, 0, -35, 112, 28, 'panel', BTN_GREEN, { slice: 12 });
  box('btn_' + id + '_ad', 'btn_' + id, -40, 1, 17, 17, 'icon_ad');
  text('btn_' + id + '_txt', 'btn_' + id, 0, 1, 'WEAR', 0.29, WHITE, { w: 330 });
}

// ---------------- DAILY: login streak and challenge ----------------
modal('daily', 324, GOLD);
text('txt_streak', 'daily_win', -122, 96, 'Login streak', 0.34, WHITE, { pivot: 'PIVOT_W', w: 700 });
for (let i = 1; i <= 7; i++) {
  const id = 'day_' + i;
  box(id, 'daily_win', -114 + (i - 1) * 38, 58, 35, 50, 'panel', C('#1e243c', 0.95), { slice: 10 });
  text(id + '_n', id, 0, 17, String(i), 0.26, C('#a4b6da'));
  box(id + '_icon', id, 0, -5, 27, 27, 'coin');
  box(id + '_check', id, 9, -14, 19, 19, 'icon_check', WHITE, { disabled: true });
}
box('btn_login', 'daily_win', 0, 12, 130, 32, 'panel', BTN_GREEN, { slice: 14 });
text('txt_login', 'btn_login', 0, 1, 'CLAIM', 0.35, WHITE, { w: 340 });
box('challenge', 'daily_win', 0, -80, 258, 128, 'panel', C('#1e243c', 0.95), { slice: 14 });
text('txt_challenge_title', 'challenge', 0, 46, 'Challenge of the day', 0.34, GOLD, { w: 720 });
box('challenge_icon', 'challenge', -92, 4, 46, 46, 'icon_bow');
box('challenge_no', 'challenge', -92, 4, 54, 6, 'square', C('#ff3b4e'), { rot: -45 });
text('txt_challenge', 'challenge', 2, 4, 'Win a battle without archers', 0.31, WHITE, { w: 420, h: 130, wrap: true });
box('challenge_reward', 'challenge', 96, 4, 44, 44, 'icon_chest');
box('btn_challenge', 'challenge', 0, -40, 146, 34, 'panel', BTN_ORANGE, { slice: 14 });
text('txt_challenge_btn', 'btn_challenge', 0, 1, 'FIGHT!', 0.35, WHITE, { w: 380 });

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
const footer = `layers {
  name: "hud_text"
}
layers {
  name: "over"
}
material: "/builtins/materials/gui.material"
adjust_reference: ADJUST_REFERENCE_PARENT
max_nodes: 1024
`;
fs.writeFileSync('main/gui/main.gui', header + out.join('') + footer);
console.log('nodes:', out.length);
