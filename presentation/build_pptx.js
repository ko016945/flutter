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

// ---------- 1. Cover ----------
pres.addSection({ title: '소개' });
let s = pres.addSlide({ masterName: 'COVER', sectionTitle: '소개' });
s.addText('기말 발표 · 2023136099 최형선', { placeholder: 'kicker' });
s.addText([{ text: '짐노트', options: { fontSize: 50, breakLine: true } }, { text: '운동 루틴과 기록을 한 곳에서', options: { fontSize: 22, color: C.accent1, breakLine: true } }, { text: '관리하는 헬스 기록 앱', options: { fontSize: 22, color: C.accent1 } }], { placeholder: 'title' });
s.addText('발표 약 20초', { placeholder: 'foot' });
card(s, '누가 쓰나요', 0.5, 3.45, 5.1, 1.1, '누가 쓰나요?', ['헬스장에서 ', B('꾸준한 운동 습관을 만들고 싶은 사람')]);
card(s, '무엇을 하나요', 0.5, 4.75, 5.1, 1.4, '앱으로 무엇을 하나요?', ['요일별 루틴을 보고', ARROW, '세트를 끝낼 때마다 체크하고', ARROW, B('체크한 세트만'), ' 기록으로 저장합니다.']);
const th = 4.4, tw = th * SHOT_R, tx0 = 5.95, tg = 0.2;
[['00_첫화면.png', '① 오늘의 운동', '루틴 보고 세트 체크'], ['07_운동기록추가.png', '② 운동 기록', '루틴 밖 운동 직접 추가'], ['06_기록목록.png', '③ 기록 목록', '날짜별로 다시 확인']]
  .forEach(([f, t, d], i) => {
    const x = tx0 + i * (tw + tg);
    s.addImage({ objectName: t, altText: t + ' 화면', path: img(f), x, y: 1.0, w: tw, h: th });
    s.addText([{ text: t, options: { bold: true, color: C.accent1, fontSize: 15, breakLine: true } }, { text: d, options: { color: C.accent4, fontSize: 12 } }],
      { objectName: t + ' 설명', isTextBox: true, x: x - 0.2, y: 1.0 + th + 0.08, w: tw + 0.4, h: 0.6, align: 'center', margin: 0 });
  });
s.addNotes(scriptNotes(1));

// ---------- 2. Problem ----------
pres.addSection({ title: '문제와 가치' });
s = pres.addSlide({ masterName: 'CONTENT', sectionTitle: '문제와 가치' });
s.addText('문제와 핵심 가치', { placeholder: 'kicker' });
s.addText('쉬었다가 다시 가면 "마지막에 뭘 했지?"', { placeholder: 'title' });
s.addText('오른쪽 화면의 날짜별 기록을 손가락으로 가리키며 설명 · 발표 약 35초', { placeholder: 'foot' });
const cw = 8.9, cx = 0.5; let cy = 1.6; const ch = 1.22, gap = 0.12;
card(s, '불편한 상황', cx, cy, cw, ch, '불편한 상황 → 생기는 손해', ['아프거나 바빠서 며칠 쉬고 다시 가면, 마지막으로 ', B('언제 무슨 운동을 했는지'), ' 기억나지 않음', ARROW, '어디서부터, 무게를 얼마로 할지 몰라 ', B('운동 흐름이 끊김')]); cy += ch + gap;
card(s, '확인한 사실', cx, cy, cw, ch, '내가 확인한 사실', ['몸이 아파 한동안 헬스장을 못 갔다가 다시 가려니, ', B('마지막 운동이 언제 무엇이었는지'), ' 기억나지 않았음 — ', B('제가 직접 겪은 일')]); cy += ch + gap;
card(s, '확인하지 못한 가정', cx, cy, cw, ch, '아직 확인하지 못한 가정', ['이 앱이 ', B('꾸준한 운동 습관'), '에 실제로 도움이 되는지는 아직 모름', ARROW, '2주 동안 써 보며 주간 목표(주 4일) 달성을 보고, 친구에게 "쉬었다 다시 시작할 때 도움이 됐는지" 물어 확인']); cy += ch + gap;
card(s, '핵심 가치', cx, cy, cw, ch, '핵심 가치', [B('세트 체크'), '만 하면 날짜별로 기록이 쌓임', ARROW, '쉬었다 와도 ', B('기록 목록'), '에서 마지막 운동을 바로 보고 이어서 시작']);
shot(s, '06_기록목록.png', 10.15, 1.6, 5.05, '👉 날짜별 기록 목록');
s.addNotes(scriptNotes(2));

// ---------- 3. Development ----------
pres.addSection({ title: '개발 과정' });
s = pres.addSlide({ masterName: 'CONTENT', sectionTitle: '개발 과정' });
s.addText('개발 과정 · 목표 달성', { placeholder: 'kicker' });
s.addText('하지 않은 운동이 기록되던 문제를 고쳤습니다', { placeholder: 'title' });
s.addText('PRD.md에 v1.0 → v1.3 버전별로 기록 · GitHub 커밋 · 발표 약 35초', { placeholder: 'foot' });
labelRows(s, [
  ['처음 (v1.0)', ['체크를 안 해도 "기록 저장"을 누르면 ', B('루틴 14세트 전체가 완료로 기록'), '. 저장 버튼이 3곳이라 두 번 저장되기도 함']],
  ['발견', ['AI에게 "사용자 입장 리뷰"를 맡겨 ', B('하지 않은 운동이 기록·통계에 섞이는 문제'), ' 발견']],
  ['변경 (v1.1~1.2)', ['체크한 세트만 저장 · 체크가 없으면 안내 · 저장 버튼 1개, 저장 후 비활성화']],
  ['결과', ['같은 상황에서 ', B('기록 0건 + "아직 완료한 세트가 없습니다" 안내')]],
], 0.5, 1.6, 1.75, 5.15, 0.72, 14);
const gx = 0.5, gy = 4.6, gw = 1.66, gg = 0.15, gh = 2.2;
[['목표', ['실제로 한 세트만 정확히 기록']],
 ['달성 기준', ['체크한 세트 수·볼륨만 저장, 다시 눌러도 늘지 않음']],
 ['입력', ['바벨로우 4세트 중 2세트만 체크 후 저장']],
 ['실제 결과', [B('2세트·1,200kg만 저장'), ', 두 번째 저장은 무시 (자동 테스트 통과)']]]
  .forEach(([t, r], i) => card(s, t, gx + i * (gw + gg), gy, gw, gh, t, r));
shot(s, '01_체크전_저장_안내.png', 7.85, 1.6, 4.95, '체크 없이 저장 → 안내');
shot(s, '03_저장완료_버튼비활성화.png', 10.5, 1.6, 4.95, '저장 후 버튼 비활성화');
s.addNotes(scriptNotes(3));

// ---------- 4. AI ----------
pres.addSection({ title: 'AI 활용' });
s = pres.addSlide({ masterName: 'CONTENT', sectionTitle: 'AI 활용' });
s.addText('AI 활용 (프롬프트 · 컨텍스트 엔지니어링)', { placeholder: 'kicker' });
s.addText('AI에 맡긴 일 한 건: "사용자 입장 리뷰 → 구현"', { placeholder: 'title' });
s.addText('같은 작업 한 건으로 다섯 항목을 설명 · 발표 약 35초 · 이어서 시연 영상(52초)', { placeholder: 'foot' });
labelRows(s, [
  ['요청', ['"사용자 입장에서 앱을 리뷰해 줘" · 조건: ', B('"코드는 수정하지 말고 제안만, 우선순위대로"')]],
  ['결과 검토', ['AI가 문제 18개를 제안 → 발표 전에는 ', B('기록이 틀어지는 2개만'), ' 구현. 실제 화면 점검에서 ', B('저장 알림이 사라지지 않는 문제'), '를 찾아 추가 수정']],
  ['제공 자료', ['앱 코드 전체(lib 폴더) → ', B('저장 함수가 체크 없이도 전체를 저장하는 부분'), '을 찾는 데 사용']],
  ['작업 규칙', ['AGENTS.md: ', B('"답변 끝에 이해도(%)를 표시하고, 불확실하면 밝힌다"'), ' → "2번도 구현해 줘"에 AI가 "리뷰 표 2번으로 이해 (90%)"라고 밝혀 엉뚱한 구현을 막음']],
], 0.5, 1.6, 1.6, 10.5, 0.95, 16);
// workflow chevrons
s.addShape(pres.shapes.ROUNDED_RECTANGLE, { objectName: '워크플로우 라벨', x: 0.5, y: 5.5, w: 1.6, h: 0.4, rectRadius: 0.08, fill: { color: C.accent1 }, line: { color: C.accent1 } });
s.addText('워크플로우', { objectName: '워크플로우 라벨 글자', isTextBox: true, x: 0.5, y: 5.5, w: 1.6, h: 0.4, fontSize: 15, bold: true, color: C.background1, align: 'center', valign: 'middle', margin: 0 });
const steps = ['리뷰', '구현', '자동 테스트', '실제 화면 확인', '버전 기록·커밋'];
const sw = 2.0, sx0 = 2.3;
steps.forEach((t, i) => {
  s.addShape(i === 0 ? pres.shapes.PENTAGON : pres.shapes.CHEVRON, { objectName: '단계 ' + t, x: sx0 + i * (sw + 0.08), y: 5.35, w: sw, h: 0.7, fill: { color: i % 2 ? C.accent6 : C.accent1 }, line: { color: C.background2, width: 1 } });
  s.addText(t, { objectName: '단계 글자 ' + t, isTextBox: true, x: sx0 + i * (sw + 0.08) + 0.3, y: 5.35, w: sw - 0.55, h: 0.7, fontSize: 14, bold: true, color: C.background1, align: 'center', valign: 'middle', margin: 0 });
});
s.addText([{ text: '→ 이 순서로 하다가 ', options: {} }, { text: '원래부터 실패하던 테스트 2개', options: { bold: true, color: C.text2 } }, { text: '와 ', options: {} }, { text: '저장 알림 문제', options: { bold: true, color: C.text2 } }, { text: '를 찾아 고침', options: {} }],
  { objectName: '워크플로우 결과', isTextBox: true, x: 2.3, y: 6.2, w: 10.5, h: 0.45, fontSize: 16, color: C.text1, margin: 0 });
s.addNotes(scriptNotes(4));

(async () => {
  await pres.writeFile({ fileName: OUT });
  await applyTheme(OUT, THEME);
  console.log('wrote', OUT);
})();
