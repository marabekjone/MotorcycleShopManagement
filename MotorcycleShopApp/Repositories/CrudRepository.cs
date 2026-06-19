using MotorcycleShopApp.Models;
using MotorcycleShopApp.Helpers;
using Microsoft.Data.SqlClient;
using System.Data;

namespace MotorcycleShopApp.Repositories;

/// <summary>
/// Generic CRUD repository using ADO.NET.
/// </summary>
public class CrudRepository
{
    private readonly DatabaseHelper _db;

    public CrudRepository(DatabaseHelper db)
    {
        _db = db;
    }

    public DataTable GetAll(EntityDefinition entity, bool includeDeleted = false)
    {
        var where = entity.SupportsSoftDelete && !includeDeleted ? " where isdeleted = 0" : string.Empty;
        var sql = $"select * from dbo.{entity.TableName}{where} order by {entity.PrimaryKey}";
        return _db.ExecuteReader(sql);
    }

    public DataTable Search(EntityDefinition entity, string fieldName, string value, bool exactMatch = false)
    {
        if (!entity.Fields.Any(f => f.Name.Equals(fieldName, StringComparison.OrdinalIgnoreCase)))
            throw new ArgumentException($"Field '{fieldName}' is not valid for {entity.DisplayName}.");

        var op = exactMatch ? "=" : "like";
        var paramValue = exactMatch ? value : $"%{value}%";
        var softDelete = entity.SupportsSoftDelete ? " and isdeleted = 0" : string.Empty;

        var sql = $"select * from dbo.{entity.TableName} where {fieldName} {op} @value{softDelete} order by {entity.PrimaryKey}";
        return _db.ExecuteReader(sql, new SqlParameter("@value", paramValue));
    }

    public DataRow? GetById(EntityDefinition entity, int id)
    {
        var sql = $"select * from dbo.{entity.TableName} where {entity.PrimaryKey} = @id";
        var table = _db.ExecuteReader(sql, new SqlParameter("@id", id));
        return table.Rows.Count > 0 ? table.Rows[0] : null;
    }

    public int Create(EntityDefinition entity, Dictionary<string, string?> values)
    {
        var insertFields = entity.Fields.Where(f => !f.IsIdentity).ToList();
        var columns = string.Join(", ", insertFields.Select(f => f.Name));
        var parameters = string.Join(", ", insertFields.Select(f => "@" + f.Name));

        var sql = $@"
            insert into dbo.{entity.TableName} ({columns})
            values ({parameters});
            select cast(scope_identity() as int);";

        var sqlParams = BuildParameters(insertFields, values);
        var result = _db.ExecuteScalar(sql, sqlParams);
        return Convert.ToInt32(result);
    }

    public int Update(EntityDefinition entity, int id, Dictionary<string, string?> values)
    {
        var updateFields = entity.Fields
            .Where(f => !f.IsIdentity && !f.IsReadOnlyOnUpdate)
            .ToList();

        var setClause = string.Join(", ", updateFields.Select(f => $"{f.Name} = @{f.Name}"));
        var sql = $"update dbo.{entity.TableName} set {setClause} where {entity.PrimaryKey} = @id";

        var sqlParams = BuildParameters(updateFields, values);
        var idParam = new SqlParameter("@id", id);
        return _db.ExecuteNonQuery(sql, sqlParams.Concat(new[] { idParam }).ToArray());
    }

    public int SoftDelete(EntityDefinition entity, int id)
    {
        if (!entity.SupportsSoftDelete)
            throw new InvalidOperationException($"{entity.DisplayName} does not support soft delete.");

        var sql = $@"
            update dbo.{entity.TableName}
            set isdeleted = 1, isactive = 0
            where {entity.PrimaryKey} = @id and isdeleted = 0";

        return _db.ExecuteNonQuery(sql, new SqlParameter("@id", id));
    }

    public int HardDelete(EntityDefinition entity, int id)
    {
        var sql = $"delete from dbo.{entity.TableName} where {entity.PrimaryKey} = @id";
        return _db.ExecuteNonQuery(sql, new SqlParameter("@id", id));
    }

    public DataTable GetForeignKeyOptions(string table, string idColumn, string displayColumn)
    {
        var sql = $"select {idColumn} as id, {displayColumn} as name from dbo.{table} where isdeleted = 0 order by {displayColumn}";
        return _db.ExecuteReader(sql);
    }

    private static SqlParameter[] BuildParameters(IEnumerable<FieldDefinition> fields, Dictionary<string, string?> values)
    {
        var list = new List<SqlParameter>();

        foreach (var field in fields)
        {
            values.TryGetValue(field.Name, out var raw);
            list.Add(new SqlParameter("@" + field.Name, ConvertValue(field, raw) ?? DBNull.Value));
        }

        return list.ToArray();
    }

    private static object? ConvertValue(FieldDefinition field, string? raw)
    {
        if (string.IsNullOrWhiteSpace(raw))
            return field.IsRequired ? throw new ArgumentException($"Field '{field.Label}' is required.") : null;

        return field.SqlType switch
        {
            "int" => int.Parse(raw),
            "decimal" => decimal.Parse(raw),
            "bit" => raw is "1" or "true" or "yes" or "y",
            "date" => DateTime.Parse(raw),
            "datetime" => DateTime.Parse(raw),
            _ => raw
        };
    }

    public static void PrintTable(DataTable table, int maxRows = 50)
    {
        if (table.Rows.Count == 0)
        {
            Console.WriteLine("  (no records found)");
            return;
        }

        var rows = table.Rows.Cast<DataRow>().Take(maxRows).ToList();
        var columns = table.Columns.Cast<DataColumn>().Select(c => c.ColumnName).ToList();

        var widths = columns.ToDictionary(
            c => c,
            c => Math.Min(30, Math.Max(c.Length, rows.Max(r => (r[c]?.ToString() ?? "").Length))));

        Console.WriteLine("  " + string.Join(" | ", columns.Select(c => Truncate(c, widths[c]).PadRight(widths[c]))));
        Console.WriteLine("  " + new string('-', widths.Values.Sum() + (columns.Count - 1) * 3));

        foreach (var row in rows)
        {
            Console.WriteLine("  " + string.Join(" | ", columns.Select(c => Truncate(row[c]?.ToString() ?? "", widths[c]).PadRight(widths[c]))));
        }

        if (table.Rows.Count > maxRows)
            Console.WriteLine($"  ... showing {maxRows} of {table.Rows.Count} rows");
    }

    private static string Truncate(string value, int max) =>
        value.Length <= max ? value : value[..(max - 3)] + "...";
}
