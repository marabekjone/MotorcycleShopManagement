# Motorcycle Shop Management System

A full-stack database management solution for a motorcycle dealership. The project includes a SQL Server database with business logic (views, triggers, stored procedures, role-based access) and a C# console application using ADO.NET for CRUD operations, search, and analytics.

## Project Structure

```
MotorcycleShopManagement/
├── Database/
│   └── MotorcycleShopDB.sql      # Single-file database deployment script
├── MotorcycleShopApp/
│   ├── Helpers/DatabaseHelper.cs   # ADO.NET ExecuteReader / ExecuteNonQuery
│   ├── Models/EntityDefinition.cs
│   ├── Repositories/CrudRepository.cs
│   ├── Services/
│   │   ├── EntityRegistry.cs       # Entity metadata for all tables
│   │   ├── EntityMenuService.cs    # Interactive CRUD menus
│   │   └── ReportService.cs        # Analytics and reports
│   ├── Program.cs                  # Hierarchical main menu
│   └── appsettings.json            # Configurable connection string
└── README.md
```

## Requirements

- **SQL Server** 2019+ (Express, Developer, or LocalDB)
- **.NET SDK** 10.0 or newer (or .NET 8.0+ with matching runtime)
- **sqlcmd** (optional, for CLI deployment)

## Quick Start

### Step 1: Deploy the Database

Run the SQL script as a user with `sysadmin` or equivalent privileges:

```powershell
sqlcmd -S localhost -E -I -i "Database\MotorcycleShopDB.sql"
```

For **LocalDB**:

```powershell
sqlcmd -S "(localdb)\MSSQLLocalDB" -E -I -i "Database\MotorcycleShopDB.sql"
```

The `-I` flag enables `QUOTED_IDENTIFIER` (required for computed columns).

Or open `Database/MotorcycleShopDB.sql` in **SQL Server Management Studio (SSMS)** and execute the entire script.

This creates database `motorcycle_shop_db` with all tables, views, triggers, procedures, roles, and test data.

### Step 2: Configure Connection String

Edit `MotorcycleShopApp/appsettings.json`:

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=motorcycle_shop_db;Trusted_Connection=True;TrustServerCertificate=True;"
  }
}
```

For SQL Server authentication:

```json
"DefaultConnection": "Server=localhost;Database=motorcycle_shop_db;User Id=sa;Password=YourPassword;TrustServerCertificate=True;"
```

You can also override via environment variable:

```powershell
$env:MS_CONNECTION_STRING = "Server=localhost;Database=motorcycle_shop_db;Trusted_Connection=True;TrustServerCertificate=True;"
```

### Step 3: Run the Console Application

```powershell
cd MotorcycleShopApp
dotnet restore
dotnet run
```

## Database Schema

### Entities (17 tables)

| Table | Description |
|-------|-------------|
| `roles` | Application roles (administrator, manager, sales, guest) |
| `app_users` | System users linked to roles |
| `categories` | Motorcycle categories (sport, cruiser, touring, etc.) |
| `brands` | Manufacturers (Yamaha, Honda, Ducati, etc.) |
| `motorcycles` | Product catalog with engine CC, year, VIN, fuel type |
| `suppliers` | Parts and bike suppliers |
| `supplier_motorcycles` | Supplier pricing and lead times |
| `warehouses` | Storage locations |
| `inventory` | Stock levels per warehouse |
| `customers` | Buyers with loyalty points and license info |
| `employees` | Staff including mechanics |
| `orders` | Sales orders |
| `order_items` | Line items per order |
| `payments` | Payment records |
| `service_appointments` | Maintenance and repair scheduling |
| `motorcycle_reviews` | Customer reviews |
| `audit_log` | Change tracking log |

### Extended Motorcycle Attributes (7+ fields)

- `engine_cc` — engine displacement
- `model_year` — manufacturing year
- `mileage_km` — odometer reading
- `fuel_type` — petrol / diesel / electric / hybrid
- `transmission` — manual / automatic / cvt
- `vin_number` — vehicle identification number
- `license_class` — required license category (A, A1, M)

### Entity Relationship Diagram

```
roles ──< app_users

categories ──< motorcycles >── brands
                    │
    suppliers ──< supplier_motorcycles
                    │
warehouses ──< inventory

customers ──< orders >── employees
                │
         order_items ──> motorcycles
                │
            payments

customers ──< service_appointments >── motorcycles
                              └── employees

customers ──< motorcycle_reviews >── motorcycles
```

### Soft Delete

Most business tables include `isactive` and `isdeleted` columns. Deletes from the app use soft delete (`isdeleted = 1, isactive = 0`) by default.

### Views

| View | Purpose |
|------|---------|
| `vw_active_motorcycles` | Active catalog with category and brand names |
| `vw_order_summary` | Orders with customer, totals, and payments |
| `vw_customer_orders` | Customer purchase history |
| `vw_inventory_status` | Stock levels with low-stock flag |
| `vw_service_schedule` | Upcoming service appointments |

### Triggers

| Trigger | Purpose |
|---------|---------|
| `trg_motorcycles_audit` | Audit insert/update/delete on motorcycles |
| `trg_order_items_validate_stock` | Prevent orders exceeding available stock |
| `trg_orders_validate_status` | Block invalid status transitions |
| `trg_customers_audit` | Log loyalty and email changes |
| `trg_service_appointments_validate` | Block past-date scheduling |

### Stored Procedures

| Procedure | Description |
|-----------|-------------|
| `sp_create_order_with_items` | Transactional order creation from JSON items |
| `sp_process_payment` | Payment processing with loyalty points |
| `sp_adjust_inventory` | Stock adjustment with audit logging |
| `sp_soft_delete_entity` | Soft delete with transaction and audit |
| `sp_write_audit_log` | Helper for audit inserts |

All procedures use `TRY...CATCH` with explicit `COMMIT` / `ROLLBACK`.

### Database Roles (GRANT/REVOKE)

| Role | Access |
|------|--------|
| `db_role_admin` | Full CRUD + execute all procedures |
| `db_role_manager` | Read all; write operational tables |
| `db_role_sales` | Customer-facing operations; no DELETE on orders |
| `db_role_guest` | Read-only via views and catalog tables |

Demo users: `ms_app_admin`, `ms_app_manager`, `ms_app_sales`, `ms_app_guest`.

## Console Application Features

### Hierarchical Menu

1. **Catalog** — Categories, Brands, Motorcycles
2. **Supply Chain** — Suppliers, Supplier Motorcycles, Warehouses, Inventory
3. **Customers & Staff** — Customers, Employees, Users, Roles
4. **Sales** — Orders, Order Items, Payments, Reviews
5. **Service** — Service Appointments
6. **Reports & Analytics** — 10 report types
7. **System** — Audit log, stored procedure demo

### CRUD Operations

Each entity supports:
- List all (with optional deleted records)
- Search / filter by text fields
- View by ID
- Create, Update
- Soft delete and hard delete

### Reports

1. Sales by Category
2. Sales by Brand
3. Top Customers
4. Low Stock Alert
5. Order Summary
6. Order Summary (by status)
7. Revenue by Month
8. Service Schedule
9. Active Motorcycles (view)
10. Inventory Status (view)

## Example SQL Queries

```sql
-- Active sport bikes under $15,000
select motorcycle_name, engine_cc, unit_price
from dbo.vw_active_motorcycles
where category_name like '%sport%' and unit_price < 15000;

-- Top 5 customers by spending
select top 5 customer_name, total_spent
from (
    select customer_name, sum(total_amount) as total_spent
    from dbo.vw_customer_orders
    where status <> 'cancelled'
    group by customer_name
) t
order by total_spent desc;

-- Low stock motorcycles
select * from dbo.vw_inventory_status where stock_status = 'low stock';

-- Create order via stored procedure
declare @order_id int;
exec dbo.sp_create_order_with_items
    @customer_id = 1,
    @employee_id = 3,
    @discount_percent = 5,
    @items_json = N'[{"motorcycle_id":1,"quantity":1,"unit_price":18999.00}]',
    @new_order_id = @order_id output;
select @order_id as new_order_id;

-- View audit trail
select top 20 * from dbo.audit_log order by changed_at desc;
```

## Test Data

The deployment script seeds:
- 30 motorcycles across 10 brands and 10 categories
- 25 customers, 6 employees, 5 app users
- 25 orders with items and payments
- 20 service appointments, 30 reviews
- Inventory across 4 warehouses

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Connection failed | Verify SQL Server is running; check server name in `appsettings.json` |
| Database not found | Run `MotorcycleShopDB.sql` first |
| Insufficient stock error | Increase inventory quantity before adding order items |
| Past appointment error | Set `appointment_date` to a future date |

## License

Educational / demonstration project.
