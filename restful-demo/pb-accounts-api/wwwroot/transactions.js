const ui = Object.fromEntries([
  'title', 'status', 'refresh', 'account', 'from', 'to', 'search', 'results', 'rows',
  'previous', 'next', 'page', 'detail', 'detail-account', 'detail-fields'
].map(id => [id, document.getElementById(id)]));
const url = new URL(location.href);
const archive = url.searchParams.get('view') === 'history';
const currency = new Intl.NumberFormat('zh-CN', { style: 'currency', currency: 'USD' });
const pageSize = 20;
const fixedColumnCount = archive ? 4 : 6;
const dateText = value => value?.slice(0, 10) ?? '';
const amountText = value => value == null ? '—' : currency.format(value);
const accountName = code => accountNames.get(code) || code;
const accountNames = new Map();
let transactions = null;
let currentPage = 1;
let pendingRequest;

if (archive) {
  ui.title.textContent = '历史记录';
  document.title = '历史记录 · CashTrak';
  document.querySelectorAll('.statement-only').forEach(element => element.remove());
}
document.querySelector(archive ? '#history-nav' : '#statement-nav').setAttribute('aria-current', 'page');

function appendAmount(row, value) {
  const cell = row.insertCell();
  cell.className = value < 0 ? 'amount negative' : 'amount';
  cell.textContent = amountText(value);
}

function showMessage(message) {
  ui.rows.replaceChildren();
  const cell = ui.rows.insertRow().insertCell();
  cell.colSpan = fixedColumnCount;
  cell.className = 'empty';
  cell.textContent = message;
}

function updatePager(totalPages) {
  ui.page.textContent = totalPages ? `${currentPage} / ${totalPages}` : '';
  ui.previous.disabled = currentPage <= 1 || !totalPages;
  ui.next.disabled = currentPage >= totalPages;
}

function showDetail(transaction) {
  const types = { D: '存款', W: '取款', C: '支票', P: '付款' };
  const fields = [
    ['入账日期', dateText(transaction.posting_date)],
    ['摘要', transaction.description],
    ['支票号码', transaction.check_number],
    ['交易编号', transaction.trans_number],
    ['金额', amountText(transaction.trans_amount)],
    ['一级支出类别', transaction.exp_category1],
    ['二级支出类别', transaction.exp_category2]
  ];
  if (!archive) {
    fields.push(['交易类型', types[transaction.post_type] || transaction.post_type],
      ['核对', transaction.cleared ? '已核对' : '未核对'],
      ['对账余额', amountText(transaction.cleared_balance)],
      ['账面余额', amountText(transaction.running_balance)],
      ['免税', transaction.tax_exempt ? '是' : '否'],
      ['备注', transaction.memo]);
  }

  ui['detail-account'].textContent = accountName(transaction.account_code);
  ui['detail-fields'].replaceChildren();
  for (const [label, value] of fields) {
    const term = document.createElement('dt');
    term.textContent = label;
    const description = document.createElement('dd');
    description.textContent = value || '—';
    ui['detail-fields'].append(term, description);
  }
  ui.detail.showModal();
}

function render() {
  if (transactions === null) return;
  const start = ui.from.value;
  const end = ui.to.value;
  if (start && end && start > end) {
    ui.results.textContent = '请检查日期范围';
    showMessage('结束日期应在开始日期当天或之后。');
    updatePager(0);
    return;
  }
  const term = ui.search.value.trim().toLowerCase();
  const account = ui.account.value;
  const rows = transactions.filter(transaction => {
    const date = dateText(transaction.posting_date);
    return (!archive || !account || transaction.account_code === account) &&
      (!start || date >= start) && (!end || date <= end) &&
      [transaction.description, transaction.trans_number, transaction.check_number]
        .some(value => (value ?? '').toLowerCase().includes(term));
  });

  const pageCount = Math.ceil(rows.length / pageSize);
  currentPage = Math.min(currentPage, pageCount || 1);
  ui.results.textContent = `共 ${rows.length} 笔交易`;
  updatePager(pageCount);
  if (!rows.length) {
    showMessage(transactions.length ? '没有符合筛选条件的交易。' : '暂无交易。');
    return;
  }

  ui.rows.replaceChildren();
  const first = (currentPage - 1) * pageSize;
  for (const transaction of rows.slice(first, first + pageSize)) {
    const row = ui.rows.insertRow();
    row.insertCell().textContent = dateText(transaction.posting_date) || '—';
    const description = document.createElement('button');
    description.type = 'button';
    description.className = 'text-button';
    description.textContent = transaction.description || '交易详情';
    description.addEventListener('click', () => showDetail(transaction));
    const descriptionCell = row.insertCell();
    descriptionCell.append(description);
    if (archive) {
      const code = document.createElement('span');
      code.className = 'code';
      code.textContent = accountName(transaction.account_code);
      descriptionCell.append(code);
    }
    row.insertCell().textContent = transaction.trans_number || '—';
    if (!archive) row.insertCell().textContent = transaction.cleared ? '已核对' : '未核对';
    appendAmount(row, transaction.trans_amount);
    if (!archive) appendAmount(row, transaction.running_balance);
  }
}

async function getRows(path, signal = AbortSignal.timeout(12000)) {
  const response = await fetch(path, { signal });
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  const payload = await response.json();
  if (!Array.isArray(payload)) throw new Error('Expected an array');
  return payload;
}

async function loadTransactions() {
  pendingRequest?.abort();
  const request = new AbortController();
  pendingRequest = request;
  const account = ui.account.value;
  ui.refresh.disabled = true;
  ui.status.className = '';
  ui.status.textContent = '正在加载交易…';
  ui.results.textContent = '正在加载…';
  transactions = null;
  showMessage('正在加载交易…');
  updatePager(0);
  try {
    const path = archive ? '/api/transactions/history'
      : '/api/accounts/' + encodeURIComponent(account) + '/statement';
    const rows = await getRows(path, AbortSignal.any([request.signal, AbortSignal.timeout(12000)]));
    if (request.signal.aborted) return;
    transactions = rows.reverse();
    currentPage = 1;
    ui.status.textContent = `更新于 ${new Date().toLocaleTimeString('zh-CN')}`;
    render();
  } catch {
    if (request.signal.aborted) return;
    ui.status.textContent = '交易加载失败，请刷新重试。';
    ui.status.className = 'error';
    ui.results.textContent = '加载失败';
    showMessage('暂时无法读取交易。');
  } finally {
    if (!request.signal.aborted) ui.refresh.disabled = false;
  }
}

async function initialize() {
  ui.refresh.disabled = true;
  try {
    const accounts = await getRows('/api/accounts');
    const options = archive ? [new Option('全部账户', '')] : [];
    for (const account of accounts) {
      const code = account.account_code.trim();
      accountNames.set(code, account.account_name || code);
      options.push(new Option(accountNames.get(code), code));
    }
    ui.account.replaceChildren(...options);
    const selected = url.searchParams.get('account');
    if (accountNames.has(selected)) ui.account.value = selected;
    ui.account.disabled = options.length === 0;
    if (!options.length) {
      ui.status.textContent = '暂无可用账户';
      ui.results.textContent = '共 0 笔交易';
      showMessage('暂无可用账户。');
      return;
    }
    await loadTransactions();
  } catch {
    ui.status.className = 'error';
    ui.status.textContent = '账户加载失败，请刷新重试。';
    ui.results.textContent = '加载失败';
    showMessage('暂时无法读取账户。');
  } finally {
    if (!pendingRequest) ui.refresh.disabled = false;
  }
}

function resetPage() {
  currentPage = 1;
  render();
}

ui.account.addEventListener('change', () => {
  if (ui.account.value) url.searchParams.set('account', ui.account.value);
  else url.searchParams.delete('account');
  history.replaceState(null, '', url);
  if (archive) resetPage();
  else loadTransactions();
});
for (const control of [ui.from, ui.to, ui.search]) control.addEventListener('input', resetPage);
ui.previous.addEventListener('click', () => { currentPage -= 1; render(); });
ui.next.addEventListener('click', () => { currentPage += 1; render(); });
ui.refresh.addEventListener('click', () => { if (ui.account.disabled) initialize(); else loadTransactions(); });

initialize();
