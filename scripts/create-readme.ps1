# PowerShell script to generate README.md for Motorcycle Shop Management project
# Usage: .\scripts\create-readme.ps1

$readmePath = Join-Path $PSScriptRoot "..\README.md"

$content = @'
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
- **.NET SDK** 8.0 or newer
- **sqlcmd** (optional, for CLI deployment)

## Quick Start

### Step 1: Deploy the Database

```powershell
sqlcmd -S localhost -E -i "Database\MotorcycleShopDB.sql"
```

### Step 2: Configure Connection String

Edit `MotorcycleShopApp/appsettings.json` with your SQL Server instance.

### Step 3: Run the Application

```powershell
cd MotorcycleShopApp
dotnet restore
dotnet run
```

See full documentation in the generated README.md file.
'@

Set-Content -Path $readmePath -Value $content -Encoding UTF8
Write-Host "README.md created at: $readmePath"
