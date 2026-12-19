const $ = id => document.getElementById(id);
const requested = new URLSearchParams(location.search).get('view');
const view = ['compare', 'tax'].includes(requested) ? requested : 'expenses';
const tax = view === 'tax';
const compare = view === 'compare';
const title = $(view).textContent;
const currency = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' });
const money = units => currency.format(units / 10000);
const units = value => Math.round(value * 10000);
const note = {
  expenses: '收支结余 = 收入 − 支出。收入取自 A 类，排除 X 类。可切换到按分类汇总。',
  compare: '预算差额 = 预算 − 实际支出。负数表示超支，实际支出排除 A、X 类。',
  tax: '按 PB 抵扣报表汇总当前及历史流水中标记为可抵扣的支出，排除 X 类。'
}[view];
const labels = tax ? ['抵扣金额'] : compare ? ['预算', '实际支出', '预算差额'] : ['收入', '支出', '收支结余'];
let records = [];
let names = new Map();

$(view).setAttribute('aria-current', 'page');
$('title').textContent = title;
document.title = title + ' · CashTrak';
if (tax) $('group').value = 'category';

function node(tag, text, className = '') {
  const el = document.createElement(tag);
  el.textContent = text;
  el.className = className;
  return el;
}

function selectOptions(id, pairs, fallback) {
  const select = $(id);
  const old = select.value;
  select.replaceChildren(...pairs.map(([value, name]) => new Option(name, value)));
  if (old && pairs.some(([value]) => String(value) === old)) select.value = old;
  else if (fallback != null) select.value = String(fallback);
}

function changeYear() {
  const codes = new Set(records.filter(row => row.year === Number($('year').value)).map(row => row.category));
  const choices = [...codes].map(code => [code, names.get(code) ?? code]);
  choices.sort((a, b) => a[1].localeCompare(b[1]));
  selectOptions('category', [['', '全部分类'], ...choices]);
  render();
}

function totals(rows) {
  let first = 0, second = 0;
  for (const row of rows) {
    if (tax || row.budget) first += row.value;
    else if (!compare && row.category === 'A') first -= row.value;
    else second += row.value;
  }
  return tax ? [first] : [first, second, first - second];
}

function card(label, value, hint) {
  const article = node('article', '', 'card');
  article.append(node('h2', label), node('strong', value), node('p', hint));
  return article;
}

function message(text) {
  const tr = document.createElement('tr');
  const td = node('td', text, 'empty');
  td.colSpan = labels.length + 2;
  tr.append(td);
  $('rows').replaceChildren(tr);
}

function render() {
  const year = Number($('year').value);
  const category = $('category').value;
  const byMonth = $('group').value === 'month';
  const rows = records.filter(row => row.year === year && (!category || row.category === category));
  const total = totals(rows);
  const monthly = Array.from({ length: 12 }, (_, i) => ({
    label: (i + 1) + ' 月', values: totals(rows.filter(row => row.month === i + 1))
  }));
  const groups = byMonth ? monthly : [...new Set(rows.map(row => row.category))].map(code => ({
    label: names.get(code) ?? code, values: totals(rows.filter(row => row.category === code))
  })).sort((a, b) => Math.abs(b.values.at(-1)) - Math.abs(a.values.at(-1)));
  $('heading').textContent = byMonth ? '月度明细' : '分类明细';
  $('results').textContent = rows.length ? year + ' 年 · ' + $('category').selectedOptions[0].text + ' · USD' : '';
  const headers = [byMonth ? '月份' : '分类', ...labels, '相对' + labels.at(-1) + '（绝对值）'];
  $('columns').replaceChildren(...headers.map((text, i) => node('th', text, i === headers.length - 1 ? 'track' : '')));
  if (!rows.length) {
    $('summary').replaceChildren();
    message('暂无符合条件的记录');
    return;
  }
  const context = year + ' 年 · ' + (category ? names.get(category) ?? category : '全部分类');
  if (tax) {
    const peak = monthly.reduce((a, b) => a.values[0] >= b.values[0] ? a : b);
    $('summary').replaceChildren(card('全年抵扣金额', money(total[0]), context),
      card('抵扣分类', new Set(rows.map(row => row.category)).size, '按支出子类统计'),
      card('最高月抵扣金额', money(peak.values[0]), peak.label));
  } else {
    $('summary').replaceChildren(...[2, 0, 1].map(i => card(labels[i], money(total[i]), context)));
  }
  const max = Math.max(1, ...groups.map(group => Math.abs(group.values.at(-1))));
  $('rows').replaceChildren(...groups.map(({ label, values }) => {
    const tr = document.createElement('tr');
    tr.insertCell().textContent = label;
    for (const value of values) tr.append(node('td', money(value), value < 0 ? 'negative amount' : 'amount'));
    const value = values.at(-1);
    const track = node('td', '', 'track');
    const bar = node('i', '', value < 0 ? 'loss' : '');
    bar.style.width = (Math.abs(value) / max * 100) + '%';
    const base = document.createElement('span');
    base.append(bar);
    track.append(base);
    tr.append(track);
    return tr;
  }));
}

async function get(path) {
  const response = await fetch('/api/' + path, { cache: 'no-store' });
  if (!response.ok) throw new Error(path);
  return response.json();
}

async function load() {
  const controls = document.querySelectorAll('.filters select, #refresh');
  controls.forEach(el => el.disabled = true);
  $('status').className = '';
  $('status').textContent = '正在加载…';
  $('summary').replaceChildren();
  $('results').textContent = '';
  message('正在加载…');
  try {
    const [actual, budgets, codes] = await Promise.all([
      get(tax ? 'reports/deductions' : 'reports/expenses'),
      compare ? get('budgets') : [],
      tax ? [] : get('codes/EXP1')
    ]);
    names = new Map(codes.map(row => [row.code, row.name]));
    records = actual.filter(row => tax || (names.has(row.category) && (!compare || row.category !== 'A')))
      .map(row => ({ ...row, value: units(row.amount) }));
    const actualYears = new Set(records.map(row => row.year));
    for (const row of budgets) {
      if (names.has(row.exp_category1)) records.push({
        year: row.year, month: row.month, category: row.exp_category1, budget: true, value: units(row.month_budget)
      });
    }
    const years = [...new Set(records.map(row => row.year))].sort((a, b) => b - a);
    const preferred = years.find(year => actualYears.has(year) &&
      (compare ? budgets.some(row => row.year === year) : tax || records.some(row => row.year === year && row.category !== 'A')));
    selectOptions('year', years.map(year => [year, year + ' 年']), preferred);
    $('status').textContent = note;
    changeYear();
    controls.forEach(el => el.disabled = false);
  } catch {
    $('status').textContent = '报表加载失败，请刷新重试。';
    $('status').className = 'error';
    message('暂时无法读取报表');
    $('refresh').disabled = false;
  }
}

$('year').onchange = changeYear;
$('category').onchange = $('group').onchange = render;
$('refresh').onclick = load;
load();
