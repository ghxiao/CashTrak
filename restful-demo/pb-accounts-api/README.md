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
