const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.resolve(__dirname, '..');
const readApp = (project) => fs.readFileSync(path.join(root, project, 'app.js'), 'utf8');

function createElement(id = '') {
  const listeners = {};
  return {
    id,
    value: '',
    textContent: '',
    innerHTML: '',
    className: '',
    style: {},
    dataset: {},
    children: [],
    addEventListener(type, handler) {
      listeners[type] = handler;
    },
    dispatch(type, event = {}) {
      listeners[type]?.(event);
    },
    replaceChildren() {
      this.children = [];
    },
    appendChild(child) {
      this.children.push(child);
    },
    setAttribute() {},
    focus() {},
  };
}

function createPixelContext() {
  const rectangles = [];
  return {
    rectangles,
    clearRect() {
      rectangles.length = 0;
    },
    fillRect(...args) {
      rectangles.push(args);
    },
    getImageData() {
      return { data: new Uint8ClampedArray(128 * 128 * 4) };
    },
  };
}

function testPixelStamp() {
  const nodes = Object.fromEntries(
    ['grid', 'preview', 'filledCount', 'inkColor', 'inkName', 'drawTool', 'eraseTool', 'clearGrid', 'downloadPng']
      .map((id) => [id, createElement(id)]),
  );
  const previewContext = createPixelContext();
  nodes.preview.getContext = () => previewContext;

  let exportedCanvas;
  const document = {
    getElementById: (id) => nodes[id],
    createElement(tag) {
      if (tag !== 'canvas') {
        return createElement(tag);
      }
      const context = createPixelContext();
      exportedCanvas = {
        width: 0,
        height: 0,
        context,
        getContext: () => context,
        toDataURL: () => 'data:image/png;base64,test',
      };
      return exportedCanvas;
    },
  };
  const context = { document, window: {} };
  vm.runInNewContext(readApp('pixel-stamp-studio'), context);

  assert.equal(context.window.PixelStamp.opaquePixelCount(), 0);
  for (let index = 0; index < 64; index += 9) {
    context.window.PixelStamp.paint(index, '#c74a4a');
  }
  context.window.PixelStamp.erase(63);
  assert.equal(context.window.PixelStamp.opaquePixelCount(), 7 * 16 * 16);
  assert.equal(previewContext.rectangles.length, 7);
  assert.equal(nodes.filledCount.textContent, 7);

  let download;
  document.createElement = (tag) => {
    if (tag === 'canvas') {
      const canvas = {
        width: 0,
        height: 0,
        context: createPixelContext(),
        getContext() { return this.context; },
        toDataURL: () => 'data:image/png;base64,test',
      };
      exportedCanvas = canvas;
      return canvas;
    }
    return { click() { download = { filename: this.download, href: this.href }; } };
  };
  nodes.downloadPng.dispatch('click');
  assert.equal(exportedCanvas.width, 128);
  assert.equal(exportedCanvas.height, 128);
  assert.equal(exportedCanvas.context.rectangles.length, 7);
  assert.equal(download.filename, 'pixel-stamp.png');
}

function testContrastChecker() {
  const nodes = new Map();
  const getElementById = (id) => {
    if (!nodes.has(id)) nodes.set(id, createElement(id));
    return nodes.get(id);
  };
  getElementById('textHex').value = '#777777';
  getElementById('bgHex').value = '#FFFFFF';
  const context = { document: { getElementById }, window: {} };
  vm.runInNewContext(readApp('contrast-checker'), context);

  const checker = context.window.ContrastChecker;
  assert.equal(checker.contrastRatio('#000000', '#FFFFFF').toFixed(2), '21.00');
  const ratio = checker.contrastRatio('#777777', '#FFFFFF');
  assert.equal(ratio.toFixed(2), '4.48');
  assert.equal(ratio >= 4.5, false);
  assert.equal(ratio >= 3, true);
  assert.equal(getElementById('normalResult').textContent, 'ต้องปรับ');
  assert.equal(getElementById('largeResult').textContent, 'ผ่าน');
}

function testSeatingPlanner() {
  const nodes = new Map();
  const getElementById = (id) => {
    if (!nodes.has(id)) nodes.set(id, createElement(id));
    return nodes.get(id);
  };
  getElementById('guestNames').value = 'เมย์\nบิว\nต้น\nฝน\nฟ้า';
  getElementById('tableCount').value = '2';
  getElementById('seatsPerTable').value = '2';

  const document = {
    getElementById,
    createElement: (tag) => createElement(tag),
  };
  const context = { document, window: {} };
  vm.runInNewContext(readApp('seating-planner'), context);
  const planner = context.window.SeatingPlanner;

  assert.deepEqual(JSON.parse(JSON.stringify(planner.getTables())), [['เมย์', 'บิว'], ['ต้น', 'ฝน']]);
  assert.deepEqual(JSON.parse(JSON.stringify(planner.getWaitlist())), ['ฟ้า']);
  planner.swapGuests('เมย์', 'ฟ้า');
  assert.deepEqual(JSON.parse(JSON.stringify(planner.getTables())), [['ฟ้า', 'บิว'], ['ต้น', 'ฝน']]);
  assert.deepEqual(JSON.parse(JSON.stringify(planner.getWaitlist())), ['เมย์']);
}

testPixelStamp();
testContrastChecker();
testSeatingPlanner();
console.log('A03-A05 focused tests passed');
