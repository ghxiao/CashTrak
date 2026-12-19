# CashTrak 账户查询 API

`Models/D_Demo_Accounts.cs` 由 PowerBuilder 2025 R2 的 .NET DataStore 转换组件从 `cashtrk2.pbl/d_demo_accounts.srd` 生成。ASP.NET Core 托管一个只读端点，使用该模型查询 PostgreSQL，并返回普通 JSON 数组。服务默认监听本机的 8766 端口。

在安装 .NET 10 SDK 和 PowerBuilder 2025 R2 .NET DataStore 插件的 Windows 环境下，从此目录运行：

```powershell
Copy-Item .env.example .env
notepad .env
dotnet run --project .\CashTrak.Accounts.Api.csproj
```

在 `.env` 中填写 `PGUSER` 和 `PGPASSWORD`，根据需要调整服务器、端口和库名。包含分号、等号、井号或首尾空格的密码可以用单引号或双引号括起来，C# 启动代码会按字面读取引号内的值。注释请单独写一行。`.env` 由 Git 忽略，API 在启动时读取项目目录的 .env。已由 ASP.NET Core 配置提供的 ConnectionStrings__CashTrak 可用于覆盖 .env。

数据库账号需要读取 `check_codes` 与 `check_detail`。若插件不在默认目录，设置 `PowerBuilderDataStoreDir` 为插件目录的绝对路径。

启动后打开 [账户总览](http://127.0.0.1:8766/)，可查看余额汇总并筛选或搜索账户。网页通过同一服务的 /api/accounts 加载数据。

也可在另一终端运行 `Invoke-RestMethod http://127.0.0.1:8766/api/accounts`。每条记录包含 `account_code`、`account_name`、`book_balance` 和 `account_group`。按 Ctrl+C 停止服务。

## 流水与历史记录

点选总览中的账户名称可打开对应的账户流水，也可通过顶部导航打开历史记录。流水和历史记录支持按日期、摘要和编号筛选，点交易摘要可查看详情。总览按账户类别展示最近交易。

新增的只读接口使用 PowerBuilder DataWindow 转换生成的模型。

- GET /api/accounts/{code}/statement 读取账户流水
- GET /api/transactions/recent?scope=ALL 读取最近交易，scope 支持 ALL、CASH、CC、LO
- GET /api/transactions/history 读取历史交易

## 预算、周期交易与分类代码

这三个页面均为只读。预算按年度汇总每月金额，点击月份筛选明细，再次点击恢复全年。周期交易可查看计划日期、提醒和备注，不执行入账。分类代码支持按类别及名称检索。

| 页面 | GET 接口 | PB DataWindow |
| --- | --- | --- |
| [支出预算](http://127.0.0.1:8766/planning.html) | /api/budgets | d_budget_maint |
| [周期交易](http://127.0.0.1:8766/planning.html?view=recurring) | /api/recurring | d_recurring_activity |
| [分类代码](http://127.0.0.1:8766/planning.html?view=codes) | /api/codes/{category} | d_code_table_maint |

类别参数支持 EXP1、EXP2、NAME。预算和周期交易使用前两类解析支出分类。数据库账号还需要对 check_history、check_budget、check_recurring 的读取权限。

## 财务报表

- [月度收支](http://127.0.0.1:8766/reports.html) 按 d_expenses_by_month 的口径合并当前及历史数据，排除 X。A 类收入按相反符号展示，结余为收入减支出。
- [预算与实际支出](http://127.0.0.1:8766/reports.html?view=compare) 按 d_expense_vs_budget 的口径排除实际流水中的 X 和 A，差额为预算减支出。优先选择同时有预算与实际支出的最近年度。
- [税务抵扣](http://127.0.0.1:8766/reports.html?view=tax) 使用 d_tax_deductions，保留原查询的 UNION 逻辑。原来的年度显示筛选由网页完成。

GET /api/reports/expenses 和 /api/reports/deductions 仅返回按年、月和分类汇总的金额。前两张报表使用已有的代码及预算接口。旧交叉表的 number(*)、month() 和 year() 由 DataWindows/d_report_expenses.srd 的 UNION ALL 和服务端分组替代。该文件为实验目录单独适配的 PB 数据源。两个新增模型均通过 Appeon .NET DataStore 转换生成。
