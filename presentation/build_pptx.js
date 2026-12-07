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

// ---------- v3: fewer words, zoomed app parts ----------
pres.defineSlideMaster({
  title: 'COVER_DARK', background: { color: '0E3A28' },
  objects: [
    { placeholder: { options: { name: 'kicker', type: 'body', x: 0.6, y: 0.5, w: 5, h: 0.4, fontSize: 15, bold: true, color: 'A8D5BE', margin: 0 }, text: '' } },
    { placeholder: { options: { name: 'title', type: 'title', x: 0.6, y: 1.6, w: 5.2, h: 3.2, fontSize: 40, bold: true, color: 'FFFFFF', valign: 'top', align: 'left', margin: 0 }, text: '' } },
  ],
});
const Z = n => path.join(P, 'screens', n);
const RATIO = 0.4697;
function T(slide, text, o) { slide.addText(text, Object.assign({ isTextBox: true, margin: 0, color: C.text1, valign: 'top' }, o)); }
function box(slide, name, x, y, w, h, fill, line) {
  slide.addShape(pres.shapes.ROUNDED_RECTANGLE, { objectName: name, x, y, w, h, rectRadius: 0.12, fill: { color: fill }, line: { color: line || fill, width: 1 } });
}
function zoom(slide, file, x, y, w, pxW, pxH, name) {
  const h = w * pxH / pxW;
  slide.addImage({ objectName: name, altText: name, path: Z(file), x, y, w, h,
    shadow: { type: 'outer', color: '000000', opacity: 0.25, blur: 8, offset: 3, angle: 90 } });
  return h;
}
function line(slide, x1, y1, x2, y2, name) {
  slide.addShape(pres.shapes.LINE, { objectName: name, x: Math.min(x1, x2), y: Math.min(y1, y2), w: Math.max(Math.abs(x2 - x1), 0.01), h: Math.max(Math.abs(y2 - y1), 0.01),
    flipV: (y2 < y1) !== (x2 < x1), line: { color: C.accent3, width: 1.5, dashType: 'dash' } });
}
function num(slide, n, x, y, d, fill, name) {
  slide.addShape(pres.shapes.OVAL, { objectName: name, x, y, w: d, h: d, fill: { color: fill }, line: { color: fill } });
  T(slide, String(n), { objectName: name + ' 숫자', x, y, w: d, h: d, fontSize: d > 0.6 ? 22 : 16, bold: true, color: C.background1, align: 'center', valign: 'middle' });
}

// ---------- 1 ----------
pres.addSection({ title: '소개' });
let s = pres.addSlide({ masterName: 'COVER_DARK', sectionTitle: '소개' });
s.addText('2023136099 최형선', { placeholder: 'kicker' });
s.addText([{ text: '짐노트', options: { fontSize: 72, breakLine: true } }, { text: '운동 루틴이랑 기록을', options: { fontSize: 24, color: 'A8D5BE', breakLine: true } }, { text: '한 곳에서 관리하는 앱', options: { fontSize: 24, color: 'A8D5BE' } }], { placeholder: 'title' });
{
  const h = 5.6, w = h * RATIO, g = 0.3, x0 = 13.333 - 0.6 - (3 * w + 2 * g), y = 0.75;
  [['cut_00_첫화면.png', '오늘의 운동', '세트 끝날 때마다 체크'], ['cut_07_운동기록추가.png', '운동 기록', '루틴에 없는 운동 추가'], ['cut_06_기록목록.png', '기록 목록', '날짜별로 다시 보기']].forEach(([f, t, d], i) => {
    const x = x0 + i * (w + g);
    s.addImage({ objectName: t, altText: t + ' 화면', path: Z(f), x, y, w, h });
    T(s, [{ text: t, options: { fontSize: 16, bold: true, color: 'FFFFFF', breakLine: true } }, { text: d, options: { fontSize: 12, color: 'A8D5BE' } }],
      { objectName: t + ' 설명', x: x - 0.15, y: y + h + 0.12, w: w + 0.3, h: 0.65, align: 'center' });
  });
}
s.addNotes(scriptNotes(1));

// ---------- 2 ----------
pres.addSection({ title: '문제' });
s = pres.addSlide({ masterName: 'CONTENT', sectionTitle: '문제' });
s.addText('문제', { placeholder: 'kicker' });
s.addText('쉬다가 다시 가면 지난번에 뭘 했는지 모름', { placeholder: 'title' });
{
  // left: what happened (vertical timeline)
  const nx = 0.6, d = 0.45, tx = 1.3;
  s.addShape(pres.shapes.LINE, { objectName: '쉰 기간 선', x: nx + d / 2, y: 1.75 + d, w: 0, h: 1.5 - d, line: { color: C.accent4, width: 2, dashType: 'dash' } });
  s.addShape(pres.shapes.OVAL, { objectName: '평소 점', x: nx, y: 1.75, w: d, h: d, fill: { color: C.accent1 }, line: { color: C.accent1 } });
  T(s, '평소처럼 운동', { objectName: '평소', x: tx, y: 1.75, w: 3, h: d, fontSize: 18, bold: true, color: C.text2, valign: 'middle' });
  T(s, '몸이 아파서 한동안 쉼', { objectName: '쉰 기간', x: tx, y: 2.3, w: 3, h: 0.6, fontSize: 15, italic: true, color: C.accent4, valign: 'middle' });
  s.addShape(pres.shapes.OVAL, { objectName: '복귀 점', x: nx, y: 3.25, w: d, h: d, fill: { color: C.accent3 }, line: { color: C.accent3 } });
  T(s, '다시 헬스장에 감', { objectName: '복귀', x: tx, y: 3.25, w: 3, h: d, fontSize: 18, bold: true, color: C.text2, valign: 'middle' });
  s.addShape(pres.shapes.ROUNDED_RECTANGULAR_CALLOUT, { objectName: '생각 말풍선', x: 4.1, y: 2.35, w: 2.8, h: 0.8, fill: { color: C.background1 }, line: { color: C.accent5, width: 1.5 } });
  T(s, '지난번에\n몇 kg 했더라?', { objectName: '생각', x: 4.1, y: 2.35, w: 2.8, h: 0.8, fontSize: 16, bold: true, color: C.text2, align: 'center', valign: 'middle' });
  box(s, '손해 상자', 0.5, 4.05, 6.4, 0.85, 'F6E3DA');
  T(s, '무게를 처음부터 다시 맞추느라 운동 흐름이 끊김', { objectName: '손해', x: 0.7, y: 4.05, w: 6.1, h: 0.85, fontSize: 16, bold: true, color: C.accent3, valign: 'middle' });
  T(s, '제가 직접 겪은 일입니다', { objectName: '근거', x: 0.5, y: 4.98, w: 6.4, h: 0.35, fontSize: 13, color: C.accent4 });
  box(s, '가정 상자', 0.5, 5.5, 6.4, 1.35, C.background1, C.accent5);
  T(s, [{ text: '아직 모르는 것', options: { fontSize: 13, bold: true, color: C.accent3, breakLine: true } }, { text: '운동 습관 만드는 데 진짜 도움이 될지', options: { fontSize: 16, bold: true, color: C.text2, breakLine: true } }, { text: '2주 써 보고, 친구한테도 써 보게 한 뒤 물어볼 예정', options: { fontSize: 13, color: C.text1 } }],
    { objectName: '가정', x: 0.7, y: 5.5, w: 6.0, h: 1.35, valign: 'middle' });
}
{
  // right: the app answer
  const zx = 7.4, zy = 1.95, zw = 12.83 - 7.4;
  T(s, '짐노트 기록 목록', { objectName: '해결 제목', x: zx, y: 1.5, w: zw, h: 0.4, fontSize: 16, bold: true, color: C.accent1 });
  const zh = zoom(s, 'zoom_기록_1103.png', zx, zy, zw, 792, 635, '11월 3일 기록 확대');
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { objectName: '지난 무게 강조', x: zx + zw * 0.07, y: zy + zh * 0.385, w: zw * 0.86, h: zh * 0.215, rectRadius: 0.08,
    fill: { color: 'FFFFFF', transparency: 100 }, line: { color: C.accent3, width: 3 } });
  T(s, '지난번 무게와 횟수를 보고 그대로 이어서 시작', { objectName: '달라지는 점', x: zx, y: zy + zh + 0.15, w: zw, h: 0.45, fontSize: 16, bold: true, color: C.text2 });
}
s.addNotes(scriptNotes(2));

// ---------- 3 ----------
pres.addSection({ title: '개발 과정' });
s = pres.addSlide({ masterName: 'CONTENT', sectionTitle: '개발 과정' });
s.addText('개발 과정', { placeholder: 'kicker' });
s.addText('체크 안 한 세트까지 저장되던 문제', { placeholder: 'title' });
function step(slide, x, y, name) {
  slide.addShape(pres.shapes.CHEVRON, { objectName: name, x, y, w: 0.28, h: 0.45, fill: { color: C.accent5 }, line: { color: C.accent5 } });
}
// row 1: before -> fix -> result
{
  const y = 1.65, h = 1.6;
  T(s, '체크 없이 저장을 눌렀을 때', { objectName: '1행 제목', x: 0.5, y: y, w: 8, h: 0.35, fontSize: 15, bold: true, color: C.accent4 });
  const cy = y + 0.45;
  box(s, '처음 상자', 0.5, cy, 3.0, h, 'F6E3DA');
  T(s, [{ text: '처음', options: { fontSize: 14, bold: true, color: C.accent3, breakLine: true } }, { text: '14세트 전부', options: { fontSize: 24, bold: true, color: C.accent3, breakLine: true } }, { text: '저장됨', options: { fontSize: 24, bold: true, color: C.accent3 } }],
    { objectName: '처음', x: 0.75, y: cy, w: 2.6, h, valign: 'middle' });
  step(s, 3.66, cy + h / 2 - 0.22, '1행 화살표 1');
  box(s, '고친 내용 상자', 4.1, cy, 3.0, h, C.accent2);
  T(s, [{ text: '고친 내용', options: { fontSize: 14, bold: true, color: C.accent1, breakLine: true } }, { text: '체크한 세트만 저장', options: { fontSize: 15, bold: true, color: C.text2, breakLine: true } }, { text: '체크 없으면 안내', options: { fontSize: 15, bold: true, color: C.text2, breakLine: true } }, { text: '저장 후 버튼 잠금', options: { fontSize: 15, bold: true, color: C.text2 } }],
    { objectName: '고친 내용', x: 4.35, y: cy, w: 2.6, h, valign: 'middle' });
  step(s, 7.26, cy + h / 2 - 0.22, '1행 화살표 2');
  const zw = h * 792 / 245;
  zoom(s, 'zoom_안내문구.png', 12.83 - zw, cy, zw, 792, 245, '안내 문구 확대');
}
// row 2: goal check
{
  const y = 4.3, h = 1.75;
  T(s, '목표 확인: 4세트 중 2세트만 체크하고 저장', { objectName: '2행 제목', x: 0.5, y, w: 8, h: 0.35, fontSize: 15, bold: true, color: C.accent4 });
  const cy = y + 0.45;
  const w1 = h * 792 / 320;
  zoom(s, 'zoom_세트체크.png', 0.5, cy, w1, 792, 320, '세트 체크 확대');
  step(s, 0.5 + w1 + 0.16, cy + h / 2 - 0.22, '2행 화살표 1');
  const x2 = 0.5 + w1 + 0.6, w2 = 3.6, h2 = w2 * 235 / 792;
  zoom(s, 'zoom_저장완료.png', x2, cy + (h - h2) / 2, w2, 792, 235, '저장 완료 확대');
  step(s, x2 + w2 + 0.16, cy + h / 2 - 0.22, '2행 화살표 2');
  const x3 = x2 + w2 + 0.6;
  box(s, '결과 상자', x3, cy, 12.83 - x3, h, C.accent1);
  T(s, [{ text: '결과', options: { fontSize: 14, color: 'A8D5BE', breakLine: true } }, { text: '2세트', options: { fontSize: 28, bold: true, color: 'FFFFFF', breakLine: true } }, { text: '1,200kg만 저장', options: { fontSize: 18, bold: true, color: 'FFFFFF', breakLine: true } }, { text: '자동 테스트 통과', options: { fontSize: 12, color: 'A8D5BE' } }],
    { objectName: '결과', x: x3 + 0.25, y: cy, w: 12.83 - x3 - 0.35, h, valign: 'middle' });
}
s.addNotes(scriptNotes(3));

// ---------- 4 ----------
pres.addSection({ title: 'AI 활용' });
s = pres.addSlide({ masterName: 'CONTENT', sectionTitle: 'AI 활용' });
s.addText('AI 활용', { placeholder: 'kicker' });
s.addText('AI한테 리뷰를 맡기고 골라서 고쳤습니다', { placeholder: 'title' });
s.addText('다음: 시연 영상', { placeholder: 'foot' });
T(s, [{ text: '18', options: { fontSize: 66, bold: true, color: C.accent4 } }, { text: '개', options: { fontSize: 20, bold: true, color: C.accent4 } }], { objectName: '제안 수', x: 0.5, y: 1.5, w: 2.0, h: 1.1, valign: 'bottom' });
T(s, 'AI가 찾은 문제', { objectName: '제안 설명', x: 0.5, y: 2.65, w: 2.2, h: 0.35, fontSize: 14, color: C.accent4 });
T(s, '›', { objectName: '화살', x: 2.6, y: 1.55, w: 0.6, h: 1.1, fontSize: 54, color: C.accent4, align: 'center', valign: 'bottom' });
T(s, [{ text: '2', options: { fontSize: 66, bold: true, color: C.accent3 } }, { text: '개', options: { fontSize: 20, bold: true, color: C.accent3 } }], { objectName: '구현 수', x: 3.3, y: 1.5, w: 1.6, h: 1.1, valign: 'bottom' });
T(s, '기록이 틀어지는 것만 고침', { objectName: '구현 설명', x: 3.3, y: 2.65, w: 3.3, h: 0.35, fontSize: 14, bold: true, color: C.accent3 });
T(s, [{ text: '요청  ', options: { bold: true, color: C.accent1 } }, { text: '"사용자 입장에서 리뷰해 줘.\n코드는 고치지 말고 우선순위대로 제안만 해 줘"', options: {} }],
  { objectName: '요청', x: 0.5, y: 3.35, w: 6.2, h: 0.75, fontSize: 15 });
T(s, [{ text: '자료  ', options: { bold: true, color: C.accent1 } }, { text: '앱 코드 전체 (저장 함수에서 원인을 찾음)', options: {} }],
  { objectName: '자료', x: 0.5, y: 4.35, w: 6.0, h: 0.4, fontSize: 15 });
// AGENTS.md code card
box(s, 'AGENTS 파일 상자', 7.0, 1.55, 5.8, 2.3, '1E2A24');
T(s, 'AGENTS.md', { objectName: 'AGENTS 파일명', x: 7.25, y: 1.7, w: 5.3, h: 0.35, fontSize: 13, bold: true, color: 'A8D5BE', fontFace: 'Consolas' });
T(s, '## 답변 규칙\n- 모든 답변의 끝에 (이해도{n}%) 표시\n- 이해도가 낮으면 불확실한 점을\n  한 줄로 밝히고, 필요하면 되묻는다', { objectName: 'AGENTS 규칙', x: 7.25, y: 2.15, w: 5.4, h: 1.6, fontSize: 15, color: 'E8F0EC', fontFace: 'Consolas' });
T(s, [{ text: '적용  ', options: { bold: true, color: C.accent1 } }, { text: '"2번도 해 줘"라고만 했을 때, 어떤 2번으로 이해했는지 먼저 밝혀서 엉뚱한 걸 고치지 않음', options: {} }],
  { objectName: '규칙 적용', x: 7.0, y: 4.05, w: 5.8, h: 0.8, fontSize: 14 });
// workflow
const wf = ['리뷰', '구현', '자동 테스트', '화면 확인'];
const wx0 = 0.9, wstep = 2.0, wy = 5.75;
s.addShape(pres.shapes.LINE, { objectName: '작업 순서 선', x: wx0 + 0.3, y: wy + 0.3, w: wstep * 3, h: 0, line: { color: C.accent5, width: 3 } });
wf.forEach((t, i) => {
  num(s, i + 1, wx0 + i * wstep, wy, 0.6, i === 3 ? C.accent3 : C.accent1, '단계 ' + t);
  T(s, t, { objectName: '단계 이름 ' + t, x: wx0 + i * wstep - 0.6, y: wy + 0.68, w: 1.8, h: 0.35, fontSize: 14, bold: true, color: C.text2, align: 'center' });
});
T(s, '화면 확인 단계에서\n저장 알림이 안 사라지는 버그를 찾아 고침', { objectName: '작업 순서 결과', x: 7.65, y: 5.7, w: 5.2, h: 0.8, fontSize: 15, color: C.text1, valign: 'middle' });
s.addNotes(scriptNotes(4));

(async () => {
  await pres.writeFile({ fileName: OUT });
  await applyTheme(OUT, THEME);
  console.log('wrote', OUT);
})();
