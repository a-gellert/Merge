const fs = require('fs');
const path = require('path');

// 1. Read i18n strings
const i18nContent = fs.readFileSync('main/modules/i18n.lua', 'utf8');
const match = i18nContent.match(/local STRINGS = \{([\s\S]*?)\n\}/);
if (!match) throw new Error('STRINGS not found in i18n.lua');

const usedChars = new Set();
for (const line of match[1].split('\n')) {
  const m = line.match(/=\s*"([^"]+)"/);
  if (m) {
    for (const ch of m[1]) {
      usedChars.add(ch);
    }
  }
}

// 2. Base charset: ASCII + Latin Extended + Cyrillic from original druid_text_bold.font
const baseChars = '¡«»¿ÀÂÆÇÈÉÊËÎÏÔÙÛÜßàáâãäæçèéêëíîïñòóôõöùûüÿŒœŸЁАБВГДЕЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдежзийклмнопрстуфхцчшщъыьэюяё—、。「」！，？ !"#$%&\'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`abcdefghijklmnopqrstuvwxyz{|}';
for (const ch of baseChars) {
  usedChars.add(ch);
}

// Additional helpful characters for UI
const extraChars = '→…•×÷±⚡★🪙💰⚔️🏹🛡️';
for (const ch of extraChars) {
  usedChars.add(ch);
}

// Read TTF cmap to verify each char exists
const ttfBuf = fs.readFileSync('main/assets/fonts/RobotoCJKSC-Bold.ttf');
function readCmap(buf) {
  const numTables = buf.readUInt16BE(4);
  let cmapOffset = 0;
  for (let i = 0; i < numTables; i++) {
    const tag = buf.toString('utf8', 12 + i * 16, 12 + i * 16 + 4);
    if (tag === 'cmap') {
      cmapOffset = buf.readUInt32BE(12 + i * 16 + 8);
      break;
    }
  }
  const numSubtables = buf.readUInt16BE(cmapOffset + 2);
  const supported = new Set();
  for (let i = 0; i < numSubtables; i++) {
    const subOffset = cmapOffset + buf.readUInt32BE(cmapOffset + 4 + i * 8 + 4);
    const format = buf.readUInt16BE(subOffset);
    if (format === 4) {
      const segCount = buf.readUInt16BE(subOffset + 6) / 2;
      const endCountOffset = subOffset + 14;
      const startCountOffset = endCountOffset + segCount * 2 + 2;
      for (let s = 0; s < segCount; s++) {
        const start = buf.readUInt16BE(startCountOffset + s * 2);
        const end = buf.readUInt16BE(endCountOffset + s * 2);
        for (let c = start; c <= end; c++) supported.add(c);
      }
    } else if (format === 12) {
      const numGroups = buf.readUInt32BE(subOffset + 12);
      for (let g = 0; g < numGroups; g++) {
        const start = buf.readUInt32BE(subOffset + 16 + g * 12);
        const end = buf.readUInt32BE(subOffset + 16 + g * 12 + 4);
        for (let c = start; c <= end; c++) supported.add(c);
      }
    }
  }
  return supported;
}

const supportedGlyphs = readCmap(ttfBuf);
const validChars = [];
const omitted = [];

// Sort characters by codepoint
const sortedChars = [...usedChars].sort((a, b) => a.codePointAt(0) - b.codePointAt(0));

for (const ch of sortedChars) {
  const cp = ch.codePointAt(0);
  if (supportedGlyphs.has(cp)) {
    validChars.push(ch);
  } else {
    omitted.push(ch);
  }
}

console.log(`Validated ${validChars.length} characters in subset (omitted ${omitted.length}: ${omitted.join(' ')})`);

// Encode into Defold protobuf escaped string
function toDefoldOctalString(str) {
  const buf = Buffer.from(str, 'utf8');
  let out = '';
  for (let i = 0; i < buf.length; i++) {
    const b = buf[i];
    if (b >= 32 && b <= 126 && b !== 34 && b !== 92) {
      out += String.fromCharCode(b);
    } else if (b === 34) {
      out += '\\"';
    } else if (b === 92) {
      out += '\\\\';
    } else {
      out += '\\' + b.toString(8).padStart(3, '0');
    }
  }
  return out;
}

const charactersString = toDefoldOctalString(validChars.join(''));

const fontContent = `font: "/main/assets/fonts/RobotoCJKSC-Bold.ttf"
material: "/builtins/fonts/font-df.material"
size: 40
outline_alpha: 1.0
outline_width: 2.0
shadow_blur: 0
output_format: TYPE_DISTANCE_FIELD
render_mode: MODE_MULTI_LAYER
characters: "${charactersString}"
`;

// Write to main/assets/fonts/game_font.font
fs.mkdirSync('main/assets/fonts', { recursive: true });
fs.writeFileSync('main/assets/fonts/game_font.font', fontContent);
console.log('Wrote main/assets/fonts/game_font.font');
