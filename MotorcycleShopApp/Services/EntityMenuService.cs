using MotorcycleShopApp.Models;
using MotorcycleShopApp.Repositories;
using System.Data;

namespace MotorcycleShopApp.Services;

/// <summary>
/// Interactive CRUD menu for a single entity.
/// </summary>
public class EntityMenuService
{
    private readonly CrudRepository _repo;
    private readonly EntityDefinition _entity;

    public EntityMenuService(CrudRepository repo, EntityDefinition entity)
    {
        _repo = repo;
        _entity = entity;
    }

    public void Run()
    {
        while (true)
        {
            Console.Clear();
            Console.WriteLine($"=== {_entity.DisplayName} Management ===");
            Console.WriteLine("1. List all records");
            Console.WriteLine("2. Search / filter");
            Console.WriteLine("3. View by ID");
            Console.WriteLine("4. Create new record");
            Console.WriteLine("5. Update record");
            Console.WriteLine("6. Soft delete record");
            if (_entity.TableName == "audit_log")
                Console.WriteLine("7. (Audit log is read-only for delete)");
            else
                Console.WriteLine("7. Hard delete record (permanent)");
            Console.WriteLine("0. Back");
            Console.Write("\nSelect option: ");

            var choice = Console.ReadLine();
            try
            {
                switch (choice)
                {
                    case "1": ListAll(); break;
                    case "2": Search(); break;
                    case "3": ViewById(); break;
                    case "4": Create(); break;
                    case "5": Update(); break;
                    case "6": SoftDelete(); break;
                    case "7": HardDelete(); break;
                    case "0": return;
                    default: Console.WriteLine("Invalid option."); break;
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"\nError: {ex.Message}");
            }

            Pause();
        }
    }

    private void ListAll()
    {
        var includeDeleted = AskYesNo("Include soft-deleted records?");
        var data = _repo.GetAll(_entity, includeDeleted);
        Console.WriteLine($"\nTotal records: {data.Rows.Count}");
        CrudRepository.PrintTable(data);
    }

    private void Search()
    {
        Console.WriteLine("\nSearchable fields:");
        var searchable = _entity.Fields.Where(f => !f.IsIdentity && f.SqlType == "nvarchar").ToList();
        for (var i = 0; i < searchable.Count; i++)
            Console.WriteLine($"  {i + 1}. {searchable[i].Label} ({searchable[i].Name})");

        Console.Write("Field number: ");
        if (!int.TryParse(Console.ReadLine(), out var idx) || idx < 1 || idx > searchable.Count)
        {
            Console.WriteLine("Invalid field.");
            return;
        }

        var field = searchable[idx - 1];
        Console.Write($"Enter search value for {field.Label}: ");
        var value = Console.ReadLine() ?? string.Empty;
        var exact = AskYesNo("Exact match?");

        var data = _repo.Search(_entity, field.Name, value, exact);
        Console.WriteLine($"\nFound: {data.Rows.Count} record(s)");
        CrudRepository.PrintTable(data);
    }

    private void ViewById()
    {
        Console.Write($"Enter {_entity.PrimaryKey}: ");
        if (!int.TryParse(Console.ReadLine(), out var id)) { Console.WriteLine("Invalid ID."); return; }

        var row = _repo.GetById(_entity, id);
        if (row == null) { Console.WriteLine("Record not found."); return; }

        PrintRow(row);
    }

    private void Create()
    {
        Console.WriteLine("\n--- Create New Record ---");
        var values = ReadFieldValues(forUpdate: false);
        var newId = _repo.Create(_entity, values);
        Console.WriteLine($"\nRecord created with ID: {newId}");
    }

    private void Update()
    {
        Console.Write($"Enter {_entity.PrimaryKey} to update: ");
        if (!int.TryParse(Console.ReadLine(), out var id)) { Console.WriteLine("Invalid ID."); return; }

        var existing = _repo.GetById(_entity, id);
        if (existing == null) { Console.WriteLine("Record not found."); return; }

        Console.WriteLine("\nCurrent values:");
        PrintRow(existing);
        Console.WriteLine("\nEnter new values (press Enter to keep current):");

        var values = ReadFieldValues(forUpdate: true, existing);
        var affected = _repo.Update(_entity, id, values);
        Console.WriteLine($"\nUpdated {affected} record(s).");
    }

    private void SoftDelete()
    {
        if (!_entity.SupportsSoftDelete)
        {
            Console.WriteLine("This entity does not support soft delete.");
            return;
        }

        Console.Write($"Enter {_entity.PrimaryKey} to soft delete: ");
        if (!int.TryParse(Console.ReadLine(), out var id)) { Console.WriteLine("Invalid ID."); return; }

        if (!AskYesNo("Confirm soft delete?")) return;

        var affected = _repo.SoftDelete(_entity, id);
        Console.WriteLine(affected > 0 ? "Record soft-deleted." : "Record not found or already deleted.");
    }

    private void HardDelete()
    {
        if (_entity.TableName == "audit_log")
        {
            Console.WriteLine("Audit log records cannot be deleted from the app.");
            return;
        }

        Console.Write($"Enter {_entity.PrimaryKey} to permanently delete: ");
        if (!int.TryParse(Console.ReadLine(), out var id)) { Console.WriteLine("Invalid ID."); return; }

        if (!AskYesNo("WARNING: This is permanent. Continue?")) return;

        var affected = _repo.HardDelete(_entity, id);
        Console.WriteLine(affected > 0 ? "Record permanently deleted." : "Record not found.");
    }

    private Dictionary<string, string?> ReadFieldValues(bool forUpdate, DataRow? existing = null)
    {
        var values = new Dictionary<string, string?>(StringComparer.OrdinalIgnoreCase);

        foreach (var field in _entity.Fields.Where(f => !f.IsIdentity && (!forUpdate || !f.IsReadOnlyOnUpdate)))
        {
            var current = existing?[field.Name]?.ToString();
            Console.Write($"{field.Label}");

            if (field.ForeignKeyTable != null)
            {
                var options = _repo.GetForeignKeyOptions(field.ForeignKeyTable, GetPkForTable(field.ForeignKeyTable), field.ForeignKeyDisplay!);
                Console.WriteLine($" (FK -> {field.ForeignKeyTable}):");
                foreach (DataRow opt in options.Rows)
                    Console.WriteLine($"    [{opt["id"]}] {opt["name"]}");
            }

            if (forUpdate && current != null)
                Console.Write($" [{current}]");

            Console.Write(": ");
            var input = Console.ReadLine();

            if (forUpdate && string.IsNullOrWhiteSpace(input))
                values[field.Name] = current;
            else
                values[field.Name] = input;
        }

        return values;
    }

    private static string GetPkForTable(string table) => table switch
    {
        "roles" => "role_id",
        "categories" => "category_id",
        "brands" => "brand_id",
        "motorcycles" => "motorcycle_id",
        "suppliers" => "supplier_id",
        "warehouses" => "warehouse_id",
        "customers" => "customer_id",
        "employees" => "employee_id",
        "orders" => "order_id",
        "app_users" => "user_id",
        _ => table.TrimEnd('s') + "_id"
    };

    private static void PrintRow(DataRow row)
    {
        foreach (DataColumn col in row.Table.Columns)
            Console.WriteLine($"  {col.ColumnName}: {row[col]}");
    }

    private static bool AskYesNo(string question)
    {
        Console.Write($"{question} (y/n): ");
        return Console.ReadLine()?.Trim().ToLowerInvariant() is "y" or "yes";
    }

    private static void Pause()
    {
        Console.WriteLine("\nPress any key to continue...");
        Console.ReadKey(true);
    }
}
