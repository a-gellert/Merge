const fs = require('fs');

// Read i18n
const i18nContent = fs.readFileSync('main/modules/i18n.lua', 'utf8');
const match = i18nContent.match(/local STRINGS = \{([\s\S]*?)\n\}/);
if (!match) throw new Error('STRINGS block not found');

const charsByLang = {};
let curLang = null;

for (const line of match[1].split('\n')) {
  const langMatch = line.match(/\[M\.LANG_([A-Z]+)\]/);
  if (langMatch) {
    curLang = langMatch[1].toLowerCase();
    charsByLang[curLang] = new Set();
  } else if (curLang) {
    const valMatch = line.match(/=\s*"([^"]+)"/);
    if (valMatch) {
      for (const c of valMatch[1]) {
        charsByLang[curLang].add(c);
      }
    }
  }
}

// Read font characters string from main/assets/fonts/game_font.font
const fontContent = fs.readFileSync('main/assets/fonts/game_font.font', 'utf8');
const fontMatch = fontContent.match(/characters:\s*"([\s\S]*?)"\n/);
if (!fontMatch) throw new Error('characters field not found in font file');

// Decode octal escapes
const rawEscaped = fontMatch[1];
const bytes = [];
let i = 0;
while (i < rawEscaped.length) {
  if (rawEscaped[i] === '\\') {
    if (rawEscaped[i + 1] >= '0' && rawEscaped[i + 1] <= '7') {
      const oct = rawEscaped.substr(i + 1, 3);
      bytes.push(parseInt(oct, 8));
      i += 4;
    } else if (rawEscaped[i + 1] === '"') {
      bytes.push(34);
      i += 2;
    } else if (rawEscaped[i + 1] === '\\') {
      bytes.push(92);
      i += 2;
    } else {
      bytes.push(rawEscaped.charCodeAt(i + 1));
      i += 2;
    }
  } else {
    bytes.push(rawEscaped.charCodeAt(i));
    i++;
  }
}

const fontDecodedString = Buffer.from(bytes).toString('utf8');
const fontCharset = new Set([...fontDecodedString]);

console.log('Total characters in font charset:', fontCharset.size);

let allPassed = true;
for (const [lang, charSet] of Object.entries(charsByLang)) {
  const missing = [...charSet].filter(c => !fontCharset.has(c));
  if (missing.length === 0) {
    console.log(`[PASS] ${lang.toUpperCase().padEnd(3)}: All ${charSet.size} unique characters present in font`);
  } else {
    console.error(`[FAIL] ${lang.toUpperCase().padEnd(3)}: MISSING ${missing.length} chars: ${missing.join(' ')}`);
    allPassed = false;
  }
}

if (allPassed) {
  console.log('\nSUCCESS: 100% font coverage verified for all 12 languages!');
} else {
  process.exit(1);
}
