using CashTrak.Accounts;
using DWNet.Data;
using Npgsql;
using SnapObjects.Data.PostgreSql;

var builder = WebApplication.CreateBuilder(args);
builder.WebHost.UseUrls("http://127.0.0.1:8766");

var connectionString = builder.Configuration.GetConnectionString("CashTrak");
if (string.IsNullOrWhiteSpace(connectionString))
{
    connectionString = ReadDotEnvConnectionString(builder.Environment.ContentRootPath);
}

var dataOptions = new PostgreSqlDataContextOptions<PostgreSqlDataContext>(connectionString);
var app = builder.Build();

app.UseDefaultFiles();
app.UseStaticFiles();

app.MapGet("/api/accounts", (HttpContext http) =>
{
    http.Response.Headers.CacheControl = "no-store";

    using var context = new PostgreSqlDataContext(dataOptions);
    var accounts = new DataStore<D_Demo_Accounts>(context);
    accounts.Retrieve();

    return accounts.Select(account => new
    {
        account_code = account.Account_Code,
        account_name = account.Account_Name,
        book_balance = account.Book_Balance,
        account_group = account.Account_Group
    }).ToArray();
});

app.MapGet("/api/accounts/{code}/statement", (string code, HttpContext http) =>
{
    if (string.IsNullOrWhiteSpace(code) || code.Length > 6)
    {
        return Results.BadRequest();
    }

    http.Response.Headers.CacheControl = "no-store";
    using var context = new PostgreSqlDataContext(dataOptions);
    var statement = new DataStore<D_Statement>(context);
    statement.Retrieve(code);

    decimal? runningBalance = null;
    decimal? clearedBalance = null;
    var rows = statement.Select(transaction =>
    {
        runningBalance = (runningBalance ?? transaction.Start_Balance ?? 0) + (transaction.Trans_Amount ?? 0);
        clearedBalance = (clearedBalance ?? transaction.Start_Balance ?? 0) +
            (transaction.Balance_Type == "Y" ? transaction.Trans_Amount ?? 0 : 0);

        return new
        {
            account_code = transaction.Account_Code.Trim(),
            posting_date = transaction.Posting_Date,
            check_number = transaction.Check_Number?.Trim(),
            trans_number = transaction.Trans_Number?.Trim(),
            description = transaction.Description?.Trim(),
            trans_amount = transaction.Trans_Amount,
            running_balance = runningBalance,
            cleared_balance = clearedBalance,
            cleared = transaction.Balance_Type == "Y",
            post_type = transaction.Post_Type,
            memo = transaction.Memo_Fld?.Trim(),
            tax_exempt = transaction.Tax_Exempt == "Y",
            exp_category1 = transaction.Exp_Category1?.Trim(),
            exp_category2 = transaction.Exp_Category2?.Trim()
        };
    }).ToArray();

    return Results.Ok(rows);
});

app.MapGet("/api/transactions/recent", (string? scope, HttpContext http) =>
{
    scope ??= "ALL";
    if (scope is not ("ALL" or "CASH" or "CC" or "LO"))
    {
        return Results.BadRequest();
    }

    http.Response.Headers.CacheControl = "no-store";
    using var context = new PostgreSqlDataContext(dataOptions);
    var recent = new DataStore<D_Demo_Recent>(context);
    recent.Retrieve(scope);

    return Results.Ok(recent.Select(transaction => new
    {
        account_code = transaction.Account_Code.Trim(),
        account_name = transaction.Account_Name,
        posting_date = transaction.Posting_Date,
        description = transaction.Description,
        trans_amount = transaction.Trans_Amount
    }).ToArray());
});

app.MapGet("/api/transactions/history", (HttpContext http) =>
{
    http.Response.Headers.CacheControl = "no-store";
    using var context = new PostgreSqlDataContext(dataOptions);
    var history = new DataStore<D_History>(context);
    history.Retrieve();

    return history.Select(transaction => new
    {
        account_code = transaction.Account_Code.Trim(),
        posting_date = transaction.Posting_Date,
        check_number = transaction.Check_Number?.Trim(),
        trans_number = transaction.Trans_Number?.Trim(),
        description = transaction.Description?.Trim(),
        trans_amount = transaction.Trans_Amount,
        exp_category1 = transaction.Exp_Category1?.Trim(),
        exp_category2 = transaction.Exp_Category2?.Trim()
    }).ToArray();
});

app.MapGet("/api/budgets", (HttpContext http) =>
{
    http.Response.Headers.CacheControl = "no-store";
    using var context = new PostgreSqlDataContext(dataOptions);
    var budgets = new DataStore<D_Budget_Maint>(context);
    budgets.Retrieve();
    return budgets.Select(row => new
    {
        year = row.Year,
        month = row.Month,
        exp_category1 = row.Exp_Category1?.Trim(),
        exp_category2 = row.Exp_Category2?.Trim(),
        month_budget = row.Month_Budget
    }).ToArray();
});

app.MapGet("/api/recurring", (HttpContext http) =>
{
    http.Response.Headers.CacheControl = "no-store";
    using var context = new PostgreSqlDataContext(dataOptions);
    var activities = new DataStore<D_Recurring_Activity>(context);
    activities.Retrieve();
    return activities.Select(row => new
    {
        account_code = row.Account_Code?.Trim(),
        description = row.Description?.Trim(),
        frequency = row.Frequency?.Trim(),
        pay_date1 = row.Pay_Date1?.Trim(),
        pay_date2 = row.Pay_Date2?.Trim(),
        last_posting_date = row.Last_Posting_Date,
        trans_amount = row.Trans_Amount,
        notification_days = row.Notification_Days,
        post_type = row.Post_Type?.Trim(),
        memo = row.Memo_Fld?.Trim(),
        exp_category1 = row.Exp_Category1?.Trim(),
        exp_category2 = row.Exp_Category2?.Trim(),
        tax_exempt = row.Tax_Exempt == "Y"
    }).ToArray();
});

app.MapGet("/api/codes/{category}", (string category, HttpContext http) =>
{
    if (category is not ("EXP1" or "EXP2" or "NAME"))
    {
        return Results.BadRequest();
    }

    http.Response.Headers.CacheControl = "no-store";
    using var context = new PostgreSqlDataContext(dataOptions);
    var codes = new DataStore<D_Code_Table_Maint>(context);
    codes.Retrieve(category);
    return Results.Ok(codes.Select(row => new
    {
        code = row.Code_Value?.Trim(),
        name = row.Code_Display?.Trim()
    }).ToArray());
});

app.MapGet("/api/reports/expenses", (HttpContext http) =>
{
    http.Response.Headers.CacheControl = "no-store";
    using var context = new PostgreSqlDataContext(dataOptions);
    var expenses = new DataStore<D_Report_Expenses>(context);
    expenses.Retrieve();
    return expenses.Where(row => row.Posting_Date.HasValue)
        .GroupBy(row => new
        {
            year = row.Posting_Date!.Value.Year,
            month = row.Posting_Date!.Value.Month,
            category = row.Exp_Category1.Trim()
        })
        .Select(group => new
        {
            group.Key.year, group.Key.month, group.Key.category,
            amount = group.Sum(row => row.Exp_Amount ?? 0)
        }).ToArray();
});

app.MapGet("/api/reports/deductions", (HttpContext http) =>
{
    http.Response.Headers.CacheControl = "no-store";
    using var context = new PostgreSqlDataContext(dataOptions);
    var deductions = new DataStore<D_Tax_Deductions>(context);
    // sel_year is a PB display filter only. The browser filters the grouped years.
    deductions.Retrieve(0d);
    return deductions.Where(row => row.Check_Detail_Posting_Date.HasValue)
        .GroupBy(row => new
        {
            year = row.Check_Detail_Posting_Date!.Value.Year,
            month = row.Check_Detail_Posting_Date!.Value.Month,
            category = row.Check_Codes_Code_Display.Trim()
        })
        .Select(group => new
        {
            group.Key.year, group.Key.month, group.Key.category,
            amount = group.Sum(row => row.Check_Detail_Exp_Amount ?? 0)
        }).ToArray();
});

app.Run();

static string ReadDotEnvConnectionString(string contentRoot)
{
    var path = Path.Combine(contentRoot, ".env");
    if (!File.Exists(path))
    {
        throw new InvalidOperationException(
            "Copy .env.example to .env in the API project directory and fill in the PostgreSQL settings.");
    }

    var settings = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
    var lineNumber = 0;
    foreach (var line in File.ReadLines(path))
    {
        lineNumber++;
        var entry = line.Trim();
        if (entry.Length == 0 || entry.StartsWith('#'))
        {
            continue;
        }

        var separator = entry.IndexOf('=');
        if (separator < 1)
        {
            throw new InvalidOperationException($"Expected NAME=value at .env line {lineNumber}.");
        }

        var name = entry[..separator].TrimEnd();
        var value = entry[(separator + 1)..].Trim();
        if (value.StartsWith('"') || value.StartsWith('\''))
        {
            if (value.Length < 2 || value[0] != value[^1])
            {
                throw new InvalidOperationException($"Unclosed quote at .env line {lineNumber}.");
            }

            value = value[1..^1];
        }

        if (!settings.TryAdd(name, value))
        {
            throw new InvalidOperationException($"Duplicate setting at .env line {lineNumber}.");
        }
    }

    var port = 5432;
    if (settings.TryGetValue("PGPORT", out var portText) &&
        (!int.TryParse(portText, out port) || port is < 1 or > 65535))
    {
        throw new InvalidOperationException("PGPORT in .env must be an integer from 1 to 65535.");
    }

    return new NpgsqlConnectionStringBuilder
    {
        Host = RequireSetting("PGHOST"),
        Port = port,
        Database = RequireSetting("PGDATABASE"),
        Username = RequireSetting("PGUSER"),
        Password = RequireSetting("PGPASSWORD"),
    }.ConnectionString;

    string RequireSetting(string name) =>
        settings.TryGetValue(name, out var value) && !string.IsNullOrWhiteSpace(value)
            ? value
            : throw new InvalidOperationException($"Fill in {name} in .env.");
}
