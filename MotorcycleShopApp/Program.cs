using MotorcycleShopApp.Helpers;
using MotorcycleShopApp.Repositories;
using MotorcycleShopApp.Services;
using Microsoft.Extensions.Configuration;

namespace MotorcycleShopApp;

/// <summary>
/// Motorcycle Shop Management - Console Application entry point.
/// </summary>
internal static class Program
{
    private static DatabaseHelper _db = null!;
    private static CrudRepository _repo = null!;
    private static ReportService _reports = null!;

    static void Main(string[] args)
    {
        Console.OutputEncoding = System.Text.Encoding.UTF8;
        LoadConfiguration(args);

        if (!_db.TestConnection(out var msg))
        {
            Console.ForegroundColor = ConsoleColor.Red;
            Console.WriteLine("Database connection failed:");
            Console.WriteLine(msg);
            Console.ResetColor();
            Console.WriteLine("\nPlease deploy Database/MotorcycleShopDB.sql and check appsettings.json.");
            Console.WriteLine("Press any key to exit...");
            Console.ReadKey();
            return;
        }

        Console.WriteLine(msg);
        Thread.Sleep(800);
        RunMainMenu();
    }

    private static void LoadConfiguration(string[] args)
    {
        var builder = new ConfigurationBuilder()
            .SetBasePath(AppContext.BaseDirectory)
            .AddJsonFile("appsettings.json", optional: false, reloadOnChange: true);

        var config = builder.Build();
        var connectionString = config.GetConnectionString("DefaultConnection")
            ?? throw new InvalidOperationException("Connection string 'DefaultConnection' not found.");

        var envCs = Environment.GetEnvironmentVariable("MS_CONNECTION_STRING");
        if (!string.IsNullOrWhiteSpace(envCs))
            connectionString = envCs;

        _db = new DatabaseHelper(connectionString);
        _repo = new CrudRepository(_db);
        _reports = new ReportService(_db);
    }

    private static void RunMainMenu()
    {
        while (true)
        {
            Console.Clear();
            PrintHeader();
            Console.WriteLine("1. Catalog (Categories, Brands, Motorcycles)");
            Console.WriteLine("2. Supply Chain (Suppliers, Warehouses, Inventory)");
            Console.WriteLine("3. Customers & Staff (Customers, Employees, Users, Roles)");
            Console.WriteLine("4. Sales (Orders, Payments, Reviews)");
            Console.WriteLine("5. Service (Service Appointments)");
            Console.WriteLine("6. Reports & Analytics");
            Console.WriteLine("7. System (Audit Log, Stored Procedures Demo)");
            Console.WriteLine("8. Test Database Connection");
            Console.WriteLine("0. Exit");
            Console.Write("\nSelect section: ");

            switch (Console.ReadLine())
            {
                case "1": ShowCatalogMenu(); break;
                case "2": ShowSupplyChainMenu(); break;
                case "3": ShowPeopleMenu(); break;
                case "4": ShowSalesMenu(); break;
                case "5": ShowServiceMenu(); break;
                case "6": ShowReportsMenu(); break;
                case "7": ShowSystemMenu(); break;
                case "8": TestConnection(); break;
                case "0": return;
                default: Console.WriteLine("Invalid option."); Pause(); break;
            }
        }
    }

    private static void ShowCatalogMenu() =>
        ShowEntitySubMenu("Catalog", "categories", "brands", "motorcycles");

    private static void ShowSupplyChainMenu() =>
        ShowEntitySubMenu("Supply Chain", "suppliers", "supplier_motorcycles", "warehouses", "inventory");

    private static void ShowPeopleMenu() =>
        ShowEntitySubMenu("Customers & Staff", "customers", "employees", "app_users", "roles");

    private static void ShowSalesMenu() =>
        ShowEntitySubMenu("Sales", "orders", "order_items", "payments", "motorcycle_reviews");

    private static void ShowServiceMenu() =>
        ShowEntitySubMenu("Service", "service_appointments");

    private static void ShowSystemMenu()
    {
        while (true)
        {
            Console.Clear();
            Console.WriteLine("=== System ===\n");
            Console.WriteLine("1. Audit Log (Read)");
            Console.WriteLine("2. Run Stored Procedure Demo");
            Console.WriteLine("0. Back");
            Console.Write("\nSelect option: ");

            switch (Console.ReadLine())
            {
                case "1":
                    var audit = EntityRegistry.All.First(e => e.TableName == "audit_log");
                    new EntityMenuService(_repo, audit).Run();
                    break;
                case "2":
                    try { _reports.RunStoredProcedureDemo(); }
                    catch (Exception ex) { Console.WriteLine($"Demo failed: {ex.Message}"); }
                    Pause();
                    break;
                case "0":
                    return;
                default:
                    Console.WriteLine("Invalid option.");
                    Pause();
                    break;
            }
        }
    }

    private static void ShowEntitySubMenu(string title, params string[] tableNames)
    {
        while (true)
        {
            Console.Clear();
            Console.WriteLine($"=== {title} ===\n");

            var entities = EntityRegistry.All.Where(e => tableNames.Contains(e.TableName)).ToList();
            for (var i = 0; i < entities.Count; i++)
                Console.WriteLine($"{i + 1}. {entities[i].DisplayName}");

            Console.WriteLine("0. Back");
            Console.Write("\nSelect entity: ");

            if (!int.TryParse(Console.ReadLine(), out var choice) || choice < 0 || choice > entities.Count)
            {
                Console.WriteLine("Invalid option.");
                Pause();
                continue;
            }

            if (choice == 0) return;

            new EntityMenuService(_repo, entities[choice - 1]).Run();
        }
    }

    private static void ShowReportsMenu()
    {
        while (true)
        {
            Console.Clear();
            Console.WriteLine("=== Reports & Analytics ===\n");
            Console.WriteLine("1. Sales by Category");
            Console.WriteLine("2. Sales by Brand");
            Console.WriteLine("3. Top Customers");
            Console.WriteLine("4. Low Stock Alert");
            Console.WriteLine("5. Order Summary (all)");
            Console.WriteLine("6. Order Summary (filter by status)");
            Console.WriteLine("7. Revenue by Month");
            Console.WriteLine("8. Service Schedule (View)");
            Console.WriteLine("9. Active Motorcycles (View)");
            Console.WriteLine("10. Inventory Status (View)");
            Console.WriteLine("0. Back");
            Console.Write("\nSelect report: ");

            try
            {
                switch (Console.ReadLine())
                {
                    case "1":
                        PrintReport("Sales by Category", _reports.SalesByCategoryReport());
                        break;
                    case "2":
                        PrintReport("Sales by Brand", _reports.SalesByBrandReport());
                        break;
                    case "3":
                        Console.Write("Top N customers [10]: ");
                        var n = int.TryParse(Console.ReadLine(), out var top) ? top : 10;
                        PrintReport("Top Customers", _reports.TopCustomersReport(n));
                        break;
                    case "4":
                        PrintReport("Low Stock", _reports.LowStockReport());
                        break;
                    case "5":
                        PrintReport("Order Summary", _reports.OrderSummaryReport());
                        break;
                    case "6":
                        Console.Write("Status (pending/confirmed/paid/shipped/delivered/cancelled): ");
                        PrintReport("Filtered Orders", _reports.OrderSummaryReport(Console.ReadLine()));
                        break;
                    case "7":
                        PrintReport("Revenue by Month", _reports.RevenueByMonthReport());
                        break;
                    case "8":
                        PrintReport("Service Schedule", _reports.ServiceScheduleReport());
                        break;
                    case "9":
                        PrintReport("Active Motorcycles", _db.ExecuteReader("select * from dbo.vw_active_motorcycles"));
                        break;
                    case "10":
                        PrintReport("Inventory Status", _db.ExecuteReader("select * from dbo.vw_inventory_status"));
                        break;
                    case "0":
                        return;
                    default:
                        Console.WriteLine("Invalid option.");
                        break;
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error: {ex.Message}");
            }

            Pause();
        }
    }

    private static void PrintReport(string title, System.Data.DataTable data)
    {
        Console.WriteLine($"\n--- {title} ---");
        CrudRepository.PrintTable(data, 100);
    }

    private static void TestConnection()
    {
        Console.Clear();
        if (_db.TestConnection(out var msg))
        {
            Console.ForegroundColor = ConsoleColor.Green;
            Console.WriteLine("Connection OK:");
            Console.WriteLine(msg);
        }
        else
        {
            Console.ForegroundColor = ConsoleColor.Red;
            Console.WriteLine("Connection FAILED:");
            Console.WriteLine(msg);
        }
        Console.ResetColor();
        Pause();
    }

    private static void PrintHeader()
    {
        Console.ForegroundColor = ConsoleColor.Cyan;
        Console.WriteLine("╔══════════════════════════════════════════════════╗");
        Console.WriteLine("║     MOTORCYCLE SHOP MANAGEMENT SYSTEM            ║");
        Console.WriteLine("║     SQL Server + ADO.NET Console Application     ║");
        Console.WriteLine("╚══════════════════════════════════════════════════╝");
        Console.ResetColor();
        Console.WriteLine();
    }

    private static void Pause()
    {
        Console.WriteLine("\nPress any key to continue...");
        Console.ReadKey(true);
    }
}
