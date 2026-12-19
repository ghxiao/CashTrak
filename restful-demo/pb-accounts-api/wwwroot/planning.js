const $ = id => document.getElementById(id);
const requested = new URLSearchParams(location.search).get('view');
const view = ['codes', 'recurring'].includes(requested) ? requested : 'budget';
const budget = view === 'budget';
const recurring = view === 'recurring';
const [title, heading, filterLabel, placeholder, columns] = {
  budget: ['支出预算', '预算明细', '支出大类', '分类名称或代码', ['月份', '支出大类', '支出子类', '预算（USD）']],
  recurring: ['周期交易', '交易计划', '账户', '摘要、账户或备注', ['摘要', '账户', '周期', '计划日期', '上次入账', '金额（USD）']],
  codes: ['分类代码', '代码明细', '代码类别', '名称或代码', ['名称', '类别', '代码']]
}[view];
const groups = { EXP1: '支出大类', EXP2: '支出子类', NAME: '收款人' };
const frequency = { W: '每周', B: '每月两次', M: '每月', S: '每半年', Y: '每年' };
const types = { C: '支票', W: '取款', D: '存款', P: '付款' };
const weekdays = { MON: '周一', TUE: '周二', WED: '周三', THU: '周四', FRI: '周五', SAT: '周六', SUN: '周日' };
const money = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' });
let data = [], month = 0;

function element(tag, text, className = '') {
  const node = document.createElement(tag);
  node.textContent = text ?? '—';
  node.className = className;
  return node;
}

$('title').textContent = title;
document.title = title + ' · CashTrak';
document.querySelector('#nav-' + view).setAttribute('aria-current', 'page');
$('heading').textContent = heading;
$('filter-label').textContent = filterLabel;
$('search').placeholder = placeholder;
$('year-label').hidden = !budget;
$('columns').append(...columns.map(label => element('th', label)));
if (recurring) $('columns').closest('table').className = 'transaction-table';

function options(select, entries) {
  const previous = select.value;
  select.replaceChildren(...entries.map(([value, text]) => new Option(text, value)));
  if (entries.some(([value]) => String(value) === previous)) select.value = previous;
}

function schedule(row) {
  const { frequency: f, pay_date1: first, pay_date2: second } = row;
  return (['B', 'S'].includes(f) ? [first, second] : [first]).filter(Boolean).map(day => {
    if (f === 'W') return weekdays[day] ?? day;
    if (f === 'S' || f === 'Y') return day.replace(/^(\d\d)(\d\d)$/, '$1/$2');
    return day + ' 日';
  }).join('、') || '—';
}

function showDetail(row) {
  $('detail-title').textContent = row.description;
  const fields = {
    '账户': row.account_code, '交易类型': types[row.post_type] ?? row.post_type,
    '单笔金额': money.format(row.trans_amount), '周期': frequency[row.frequency] ?? row.frequency,
    '计划日期': schedule(row), '上次入账': row.last_posting_date?.slice(0, 10),
    '提前提醒': row.notification_days == null ? '—' : row.notification_days + ' 天',
    '支出大类': row.primary, '支出子类': row.secondary, '免税标记': row.tax_exempt ? '是' : '否',
    '备注': row.memo || '—'
  };
  $('fields').replaceChildren(...Object.entries(fields).flatMap(([label, value]) =>
    [element('dt', label), element('dd', value)]));
  $('detail').showModal();
}

function renderRow(row) {
  const tr = document.createElement('tr');
  if (budget) {
    tr.insertCell().textContent = row.month + ' 月';
    for (const [name, code] of [[row.primary, row.exp_category1], [row.secondary, row.exp_category2]]) {
      tr.insertCell().append(name, element('span', code, 'code'));
    }
    tr.append(element('td', money.format(row.month_budget), 'amount'));
  } else if (recurring) {
    const button = element('button', row.description, 'text-button');
    button.onclick = () => showDetail(row);
    tr.insertCell().append(button, element('span', types[row.post_type] ?? row.post_type, 'code'));
    const link = element('a', row.account_code);
    link.href = '/transactions.html?account=' + encodeURIComponent(row.account_code);
    tr.insertCell().append(link);
    tr.insertCell().append(element('span', frequency[row.frequency] ?? row.frequency, 'pill'));
    tr.append(element('td', schedule(row)), element('td', row.last_posting_date?.slice(0, 10)),
      element('td', money.format(row.trans_amount), 'amount'));
  } else {
    tr.append(element('td', row.name), element('td', groups[row.group]), element('td', row.code, 'amount'));
  }
  return tr;
}

function renderChart(rows) {
  const totals = Array(12).fill(0);
  for (const row of rows) totals[row.month - 1] += Math.round(row.month_budget * 100);
  const peak = Math.max(1, ...totals);
  $('months').replaceChildren(...totals.map((total, index) => {
    const number = index + 1;
    const button = document.createElement('button');
    button.setAttribute('aria-label', number + ' 月预算 ' + money.format(total / 100));
    button.setAttribute('aria-pressed', month === number);
    button.style.setProperty('--share', (100 * total / peak) + '%');
    button.append(element('span', (total / 100).toLocaleString('en-US')), element('i', ''), number + ' 月');
    button.onclick = () => {
      month = month === number ? 0 : number;
      render();
      $('months').children[index].focus();
    };
    return button;
  }));
  $('chart').hidden = false;
  $('status').textContent = $('year').value + ' 年 · 筛选后全年预算 ' +
    money.format(totals.reduce((a, b) => a + b, 0) / 100) + ' · 点击月份查看明细，再次点击显示全年';
}

function message(text) {
  const tr = document.createElement('tr');
  const td = element('td', text, 'empty');
  td.colSpan = columns.length;
  tr.append(td);
  $('rows').replaceChildren(tr);
}

function render() {
  const query = $('search').value.trim().toLowerCase();
  const filter = $('filter').value;
  let visible = data.filter(row => (!budget || row.year === Number($('year').value)) &&
    (!filter || filter === (budget ? row.exp_category1 : recurring ? row.account_code : row.group)) &&
    [row.name, row.code, row.primary, row.secondary, row.exp_category1, row.exp_category2,
      row.description, row.account_code, row.memo].join(' ').toLowerCase().includes(query));
  let summary = '';
  if (budget && data.length) {
    renderChart(visible);
    if (month) visible = visible.filter(row => row.month === month);
    const cents = visible.reduce((sum, row) => sum + Math.round(row.month_budget * 100), 0);
    summary = (month ? month + ' 月' : '全年') + '合计 ' + money.format(cents / 100) + ' · ';
  }
  $('results').textContent = summary + visible.length + ' 条记录';
  if (visible.length) $('rows').replaceChildren(...visible.map(renderRow));
  else message('没有符合条件的记录');
}

async function get(path) {
  const response = await fetch('/api/' + path, { cache: 'no-store' });
  if (!response.ok) throw new Error(path);
  return response.json();
}

async function load() {
  const controls = document.querySelectorAll('.filters input, .filters select, #refresh');
  controls.forEach(control => control.disabled = true);
  $('status').className = '';
  $('status').textContent = '正在加载…';
  $('chart').hidden = true;
  $('results').textContent = '';
  message('正在加载…');
  try {
    const categories = view === 'codes' ? Object.keys(groups) : ['EXP1', 'EXP2'];
    const [rows, ...lists] = await Promise.all([
      view === 'codes' ? [] : get(budget ? 'budgets' : 'recurring'),
      ...categories.map(group => get('codes/' + group))
    ]);
    const names = Object.fromEntries(categories.map((group, i) =>
      [group, new Map(lists[i].map(item => [item.code, item.name]))]));
    data = rows.map(row => ({ ...row, primary: names.EXP1.get(row.exp_category1) ?? row.exp_category1 ?? '—',
      secondary: names.EXP2.get(row.exp_category2) ?? row.exp_category2 ?? '—' }));
    if (budget) {
      data.sort((a, b) => a.month - b.month || a.primary.localeCompare(b.primary) || a.secondary.localeCompare(b.secondary));
      const years = [...new Set(data.map(row => row.year))].sort((a, b) => b - a);
      options($('year'), years.map(year => [year, year + ' 年']));
      const codes = [...new Set(data.map(row => row.exp_category1))].sort();
      options($('filter'), [['', '全部大类'], ...codes.map(code => [code, names.EXP1.get(code) ?? code])]);
      $('status').textContent = '暂无预算数据';
    } else if (recurring) {
      const accounts = [...new Set(data.map(row => row.account_code))].sort();
      options($('filter'), [['', '全部账户'], ...accounts.map(code => [code, code])]);
      $('status').textContent = '点击摘要查看提醒和备注 · 点击账户查看流水';
    } else {
      data = lists.flatMap((list, i) => list.map(row => ({ ...row, group: categories[i] })));
      options($('filter'), [['', '全部类别'], ...Object.entries(groups)]);
      $('status').textContent = '查询支出分类和收款人对应的代码';
    }
    render();
    controls.forEach(control => control.disabled = false);
  } catch {
    $('status').className = 'error';
    $('status').textContent = '加载失败，请刷新重试。';
    message('暂时无法读取数据');
    $('refresh').disabled = false;
  }
}

$('search').oninput = render;
$('filter').onchange = $('year').onchange = () => { month = 0; render(); };
$('refresh').onclick = load;
load();
