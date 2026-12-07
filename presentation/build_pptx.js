const pptxgen = require('pptxgenjs');
const fs = require('fs');
const path = require('path');
// Requires the pptx skill's apply_theme.js; set PPTX_SKILL_DIR to its folder.
const { applyTheme } = require(path.join(process.env.PPTX_SKILL_DIR || '.', 'scripts/apply_theme.js'));

const P = 'C:/Projects/flutter/presentation';
const OUT = process.argv[2] || path.join(P, '발표자료.pptx');
const img = n => path.join(P, 'screens', n);
const SHOT_R = 920 / 1890; // screenshot w/h
const SCRIPT = fs.readFileSync(path.join(P, 'script.md'), 'utf8').replace(/^﻿/, '').replace(/\r/g, '');
function scriptNotes(n) {
  const m = SCRIPT.split(/\n## /).find(sec => sec.startsWith(n + '장'));
  return m.split('\n').slice(1).join('\n').replace(/\*\*/g, '').trim();
}

const THEME = {
  name: 'Health Green',
  headFontFace: 'Malgun Gothic',
  bodyFontFace: 'Malgun Gothic',
  colors: {
    dk1: '1A221E', lt1: 'FFFFFF', dk2: '0E3A28', lt2: 'F4F6F5',
    accent1: '144D36', accent2: 'DCEBE3', accent3: 'A74420', accent4: '5D6A64',
    accent5: 'DCE4DF', accent6: '2E7D5B', hlink: '144D36', folHlink: '5D6A64',
  },
};

const pres = new pptxgen();
pres.layout = 'LAYOUT_WIDE'; // 13.333 x 7.5
pres.theme = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
pres.title = '짐노트 기말 발표';
pres.author = '최형선';
const C = pres.SchemeColor;

const kicker = { placeholder: { options: { name: 'kicker', type: 'body', x: 0.5, y: 0.3, w: 9, h: 0.35, fontSize: 13, bold: true, color: C.accent1, margin: 0 }, text: '' } };
const footer = { placeholder: { options: { name: 'foot', type: 'body', x: 0.5, y: 7.05, w: 10.5, h: 0.3, fontSize: 11, color: C.accent4, margin: 0 }, text: '' } };
const slideNum = { x: 12.1, y: 0.3, w: 0.75, h: 0.35, fontSize: 13, bold: true, color: C.accent4, align: 'right' };

pres.defineSlideMaster({
  title: 'COVER', background: { color: 'F4F6F5' },
  objects: [kicker, footer,
    { placeholder: { options: { name: 'title', type: 'title', x: 0.5, y: 0.95, w: 5.1, h: 2.0, fontSize: 32, bold: true, color: C.text2, valign: 'top', align: 'left', margin: 0 }, text: '' } }],
  slideNumber: slideNum,
});
pres.defineSlideMaster({
  title: 'CONTENT', background: { color: 'F4F6F5' },
  objects: [kicker, footer,
    { placeholder: { options: { name: 'title', type: 'title', x: 0.5, y: 0.7, w: 12.3, h: 0.7, fontSize: 30, bold: true, color: C.text2, valign: 'middle', align: 'left', margin: 0 }, text: '' } }],
  slideNumber: slideNum,
});

function card(slide, name, x, y, w, h, title, runs) {
  slide.addShape(pres.shapes.ROUNDED_RECTANGLE, { objectName: name + ' 카드', x, y, w, h, rectRadius: 0.12, fill: { color: C.background1 }, line: { color: C.accent5, width: 1 } });
  const body = [{ text: title, options: { bold: true, color: C.accent1, fontSize: 16, breakLine: true, paraSpaceAfter: 4 } }];
  runs.forEach(r => body.push(typeof r === 'string' ? { text: r, options: { fontSize: 14, color: C.text1 } } : { text: r.t, options: Object.assign({ fontSize: 14, color: C.text1 }, r.o) }));
  slide.addText(body, { objectName: name, isTextBox: true, x: x + 0.15, y: y + 0.08, w: w - 0.3, h: h - 0.16, valign: 'top', margin: 0.05 });
}
const B = t => ({ t, o: { bold: true, color: C.text2 } });
const ARROW = { t: ' → ', o: { bold: true, color: C.accent1 } };

function shot(slide, file, x, y, h, caption) {
  const w = h * SHOT_R;
  slide.addImage({ objectName: caption, altText: caption, path: img(file), x, y, w, h, rounding: false });
  slide.addText(caption, { objectName: caption + ' 설명', isTextBox: true, x: x - 0.4, y: y + h + 0.03, w: w + 0.8, h: 0.3, fontSize: 12, bold: true, color: C.accent1, align: 'center', margin: 0 });
}

function labelRows(slide, rows, x, y, labelW, textW, rowH, fontSize) {
  rows.forEach(([k, runs], i) => {
    const yy = y + i * rowH;
    slide.addShape(pres.shapes.ROUNDED_RECTANGLE, { objectName: k + ' 라벨', x, y: yy, w: labelW, h: 0.4, rectRadius: 0.08, fill: { color: C.accent1 }, line: { color: C.accent1 } });
    slide.addText(k, { objectName: k + ' 라벨 글자', isTextBox: true, x, y: yy, w: labelW, h: 0.4, fontSize: fontSize - 1, bold: true, color: C.background1, align: 'center', valign: 'middle', margin: 0 });
    const body = runs.map(r => typeof r === 'string' ? { text: r, options: { fontSize, color: C.text1 } } : { text: r.t, options: Object.assign({ fontSize, color: C.text1 }, r.o) });
    slide.addText(body, { objectName: k + ' 내용', isTextBox: true, x: x + labelW + 0.2, y: yy - 0.02, w: textW, h: rowH - 0.08, valign: 'top', margin: 0.03 });
  });
}

// ---------- helpers for the visual deck ----------
function phone(slide, file, x, y, h, name) {
  const w = h * 0.4697;
  slide.addImage({ objectName: name, altText: name + ' 화면', path: img('crop_' + file), x, y, w, h });
  return w;
}
function tag(slide, text, x, y, w, h, fill, color, fontSize, name) {
  slide.addShape(pres.shapes.ROUNDED_RECTANGLE, { objectName: name + ' 배경', x, y, w, h, rectRadius: Math.min(0.2, h / 2), fill: { color: fill }, line: { color: fill } });
  slide.addText(text, { objectName: name, isTextBox: true, x, y, w, h, fontSize, bold: true, color, align: 'center', valign: 'middle', margin: 0.05 });
}
function badge(slide, n, x, y, name) {
  slide.addShape(pres.shapes.OVAL, { objectName: name + ' 번호', x, y, w: 0.5, h: 0.5, fill: { color: C.accent1 }, line: { color: C.background1, width: 2 } });
  slide.addText(String(n), { objectName: name + ' 번호 글자', isTextBox: true, x, y, w: 0.5, h: 0.5, fontSize: 18, bold: true, color: C.background1, align: 'center', valign: 'middle', margin: 0 });
}
function arrow(slide, x1, y1, x2, y2, name) {
  slide.addShape(pres.shapes.LINE, { objectName: name, x: Math.min(x1, x2), y: Math.min(y1, y2), w: Math.abs(x2 - x1) || 0.01, h: Math.abs(y2 - y1) || 0.01,
    flipH: x2 < x1, flipV: y2 < y1, line: { color: C.accent3, width: 3, endArrowType: 'triangle' } });
}

// ---------- 1. Cover ----------
pres.addSection({ title: '소개' });
let s = pres.addSlide({ masterName: 'COVER', sectionTitle: '소개' });
s.addText('기말 발표 · 2023136099 최형선', { placeholder: 'kicker' });
s.addText([{ text: '짐노트', options: { fontSize: 66, breakLine: true } }, { text: '꾸준히 운동하고 싶은 사람의', options: { fontSize: 20, color: C.accent1, breakLine: true } }, { text: '운동 기록 앱', options: { fontSize: 20, color: C.accent1 } }], { placeholder: 'title' });
[['1', '세트마다 체크'], ['2', '루틴 밖 운동 추가'], ['3', '날짜별로 다시 확인']].forEach(([n, t], i) => {
  const y = 3.7 + i * 0.85;
  badge(s, n, 0.5, y, t);
  s.addText(t, { objectName: t, isTextBox: true, x: 1.2, y, w: 3.6, h: 0.5, fontSize: 21, bold: true, color: C.text2, valign: 'middle', margin: 0 });
});
{
  const h = 5.3, w = h * 0.4697, x0 = 4.96, g = 0.2;
  [['00_첫화면.png', '오늘의 운동'], ['07_운동기록추가.png', '운동 기록'], ['06_기록목록.png', '기록 목록']].forEach(([f, t], i) => {
    const x = x0 + i * (w + g);
    phone(s, f, x, 0.85, h, t);
    badge(s, i + 1, x + w / 2 - 0.25, 0.85 + h - 0.15, t);
  });
}
s.addNotes(scriptNotes(1));

// ---------- 2. Problem ----------
pres.addSection({ title: '문제와 가치' });
s = pres.addSlide({ masterName: 'CONTENT', sectionTitle: '문제와 가치' });
s.addText('문제와 핵심 가치', { placeholder: 'kicker' });
s.addText('쉬었다 가면 "마지막에 뭘 했지?"', { placeholder: 'title' });
s.addText('오른쪽 기록 목록 화면을 손가락으로 가리키며 설명', { placeholder: 'foot' });
['아파서 한동안 쉼', '마지막 운동이 기억 안 남', '무게·순서 몰라 흐름이 끊김'].forEach((t, i) => {
  const y = 1.75 + i * 1.05;
  tag(s, t, 0.5, y, 4.6, 0.7, i === 2 ? 'F6E3DA' : C.background1, i === 2 ? C.accent3 : C.text2, 20, '문제 ' + (i + 1));
  if (i < 2) s.addText('▼', { objectName: '화살표 ' + i, isTextBox: true, x: 2.55, y: y + 0.68, w: 0.5, h: 0.35, fontSize: 14, color: C.accent4, align: 'center', margin: 0 });
});
s.addText('직접 겪은 일', { objectName: '확인한 사실 출처', isTextBox: true, x: 0.5, y: 4.85, w: 4.6, h: 0.35, fontSize: 14, italic: true, color: C.accent4, margin: 0 });
tag(s, '아직 모름: 습관에 정말 도움이 될까?', 0.5, 5.45, 4.6, 0.55, C.accent2, C.text2, 16, '가정');
s.addText('→ 2주 써 보기 · 친구에게 물어보기', { objectName: '가정 확인 방법', isTextBox: true, x: 0.5, y: 6.05, w: 4.6, h: 0.4, fontSize: 15, color: C.text1, margin: 0 });
{
  const h = 5.35, x = 9.9, y = 1.55, w = phone(s, '06_기록목록.png', x, y, h, '기록 목록');
  tag(s, '체크하면 날짜별로 자동 기록', 5.6, 2.35, 3.5, 0.9, C.accent1, C.background1, 18, '핵심 기능');
  s.addText('쉬었다 와도 마지막 운동을 보고 바로 이어서 시작', { objectName: '달라지는 점', isTextBox: true, x: 5.6, y: 3.4, w: 3.5, h: 0.9, fontSize: 16, bold: true, color: C.text2, margin: 0 });
  arrow(s, 9.1, 2.8, x + 0.2, y + h * 0.235, '기록 가리키는 화살표');
}
s.addNotes(scriptNotes(2));

// ---------- 3. Development ----------
pres.addSection({ title: '개발 과정' });
s = pres.addSlide({ masterName: 'CONTENT', sectionTitle: '개발 과정' });
s.addText('개발 과정 · 목표 달성', { placeholder: 'kicker' });
s.addText('체크한 세트만 기록되게 고쳤습니다', { placeholder: 'title' });
s.addText('PRD.md에 v1.0 → v1.4 버전별 기록 · GitHub 커밋', { placeholder: 'foot' });
s.addShape(pres.shapes.ROUNDED_RECTANGLE, { objectName: '처음 카드', x: 0.5, y: 1.65, w: 5.6, h: 1.55, rectRadius: 0.12, fill: { color: 'F6E3DA' }, line: { color: 'F6E3DA' } });
s.addText([{ text: '처음', options: { fontSize: 16, bold: true, color: C.accent3, breakLine: true } }, { text: '체크 0개여도 14세트 전부 저장', options: { fontSize: 22, bold: true, color: C.text1 } }],
  { objectName: '처음 동작', isTextBox: true, x: 0.75, y: 1.75, w: 5.2, h: 1.35, valign: 'middle', margin: 0 });
s.addText('▼', { objectName: '처음에서 지금으로', isTextBox: true, x: 3.05, y: 3.25, w: 0.5, h: 0.35, fontSize: 16, color: C.accent4, align: 'center', margin: 0 });
s.addShape(pres.shapes.ROUNDED_RECTANGLE, { objectName: '지금 카드', x: 0.5, y: 3.65, w: 5.6, h: 1.55, rectRadius: 0.12, fill: { color: C.accent2 }, line: { color: C.accent2 } });
s.addText([{ text: '지금', options: { fontSize: 16, bold: true, color: C.accent1, breakLine: true } }, { text: '체크한 세트만 저장 · 안내 · 버튼 잠금', options: { fontSize: 22, bold: true, color: C.text1 } }],
  { objectName: '지금 동작', isTextBox: true, x: 0.75, y: 3.75, w: 5.2, h: 1.35, valign: 'middle', margin: 0 });
s.addShape(pres.shapes.ROUNDED_RECTANGLE, { objectName: '목표 카드', x: 0.5, y: 5.4, w: 5.6, h: 1.45, rectRadius: 0.12, fill: { color: C.accent1 }, line: { color: C.accent1 } });
s.addText([{ text: '목표 확인 · 4세트 중 2세트만 체크', options: { fontSize: 15, color: C.accent2, breakLine: true } }, { text: '2세트 · 1,200kg만 저장 ✓', options: { fontSize: 26, bold: true, color: C.background1 } }],
  { objectName: '목표 달성', isTextBox: true, x: 0.75, y: 5.45, w: 5.2, h: 1.35, valign: 'middle', margin: 0 });
{
  const h = 4.85, y = 1.6, xa = 6.9, gap = 0.6;
  const w1 = phone(s, '01_체크전_저장_안내.png', xa, y, h, '체크 없이 저장 시 안내');
  tag(s, '체크 0개 → 0건 + 안내', xa - 0.2, y + h + 0.1, w1 + 0.4, 0.45, C.background1, C.text2, 15, '안내 설명');
  phone(s, '03_저장완료_버튼비활성화.png', xa + w1 + gap, y, h, '저장 후 버튼 잠금');
  tag(s, '저장 후 버튼 잠금', xa + w1 + gap - 0.2, y + h + 0.1, w1 + 0.4, 0.45, C.background1, C.text2, 15, '잠금 설명');
}
s.addNotes(scriptNotes(3));

// ---------- 4. AI ----------
pres.addSection({ title: 'AI 활용' });
s = pres.addSlide({ masterName: 'CONTENT', sectionTitle: 'AI 활용' });
s.addText('AI 활용', { placeholder: 'kicker' });
s.addText('AI와 함께 문제를 찾고 고쳤습니다', { placeholder: 'title' });
s.addText('이어서 시연 영상 (52초)', { placeholder: 'foot' });
function bubble(text, x, y, w, h, me, fs, name) {
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { objectName: name + ' 말풍선', x, y, w, h, rectRadius: 0.2, fill: { color: me ? C.accent1 : C.background1 }, line: { color: me ? C.accent1 : C.accent5, width: 1 } });
  s.addText(text, { objectName: name, isTextBox: true, x: x + 0.2, y, w: w - 0.4, h, fontSize: fs, bold: me, color: me ? C.background1 : C.text1, valign: 'middle', margin: 0 });
}
s.addText('나 → AI', { objectName: '대화 라벨', isTextBox: true, x: 0.5, y: 1.55, w: 3, h: 0.35, fontSize: 14, bold: true, color: C.accent4, margin: 0 });
bubble('"사용자 입장에서 리뷰해 줘.\n코드는 고치지 말고 우선순위대로 제안만"', 1.3, 1.95, 5.3, 1.05, true, 16, '요청');
tag(s, '자료: 앱 코드 전체', 1.3, 3.1, 2.6, 0.4, C.accent2, C.text2, 13, '제공 자료');
bubble('문제 18개 제안\n체크 없이 전체 저장하는 함수 발견', 0.5, 3.7, 5.3, 1.05, false, 16, 'AI 결과');
tag(s, '→ 기록 정확성 관련 2개만 구현', 0.5, 4.9, 5.3, 0.55, 'F6E3DA', C.accent3, 16, '결과 검토');
// AGENTS.md
s.addShape(pres.shapes.ROUNDED_RECTANGLE, { objectName: '규칙 카드', x: 7.0, y: 1.55, w: 5.8, h: 3.9, rectRadius: 0.15, fill: { color: C.background1 }, line: { color: C.accent5, width: 1 } });
s.addText('AGENTS.md 규칙', { objectName: '규칙 제목', isTextBox: true, x: 7.3, y: 1.7, w: 5.2, h: 0.4, fontSize: 16, bold: true, color: C.accent1, margin: 0 });
s.addText('"답변 끝에 이해도(%)를 쓰고,\n불확실하면 밝힌다"', { objectName: '규칙 내용', isTextBox: true, x: 7.3, y: 2.15, w: 5.2, h: 0.85, fontSize: 18, bold: true, color: C.text2, margin: 0 });
tag(s, '나: "2번도 해 줘"', 9.1, 3.2, 3.4, 0.55, C.accent1, C.background1, 15, '규칙 적용 요청');
tag(s, 'AI: "리뷰 표 2번으로 이해 (이해도90%)"', 7.3, 3.95, 5.2, 0.55, C.background2, C.text1, 15, '규칙 적용 답변');
s.addText('→ 엉뚱한 작업을 미리 막음', { objectName: '규칙 효과', isTextBox: true, x: 7.3, y: 4.7, w: 5.2, h: 0.45, fontSize: 16, bold: true, color: C.accent3, margin: 0 });
// workflow
const steps = ['리뷰', '구현', '자동 테스트', '화면 확인'];
const sw = 2.05, sx0 = 0.5;
steps.forEach((t, i) => {
  s.addShape(i === 0 ? pres.shapes.PENTAGON : pres.shapes.CHEVRON, { objectName: '단계 ' + t, x: sx0 + i * (sw + 0.08), y: 5.85, w: sw, h: 0.75, fill: { color: i % 2 ? C.accent6 : C.accent1 }, line: { color: C.background2, width: 1 } });
  s.addText(t, { objectName: '단계 글자 ' + t, isTextBox: true, x: sx0 + i * (sw + 0.08) + 0.3, y: 5.85, w: sw - 0.55, h: 0.75, fontSize: 16, bold: true, color: C.background1, align: 'center', valign: 'middle', margin: 0 });
});
s.addText('→ 안 사라지는 저장 알림을\n    찾아서 고침', { objectName: '워크플로우 결과', isTextBox: true, x: 9.25, y: 5.75, w: 3.6, h: 0.95, fontSize: 16, bold: true, color: C.text2, valign: 'middle', margin: 0 });
s.addNotes(scriptNotes(4));

(async () => {
  await pres.writeFile({ fileName: OUT });
  await applyTheme(OUT, THEME);
  console.log('wrote', OUT);
})();
