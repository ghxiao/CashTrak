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
