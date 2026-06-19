using Microsoft.Data.SqlClient;
using System.Data;

namespace MotorcycleShopApp.Helpers;

/// <summary>
/// ADO.NET helper for executing queries against SQL Server.
/// </summary>
public class DatabaseHelper
{
    private readonly string _connectionString;

    public DatabaseHelper(string connectionString)
    {
        _connectionString = connectionString;
    }

    public SqlConnection CreateConnection() => new(_connectionString);

    /// <summary>
    /// Executes a SELECT query and returns a DataTable.
    /// </summary>
    public DataTable ExecuteReader(string sql, params SqlParameter[] parameters)
    {
        using var connection = CreateConnection();
        using var command = new SqlCommand(sql, connection);
        command.Parameters.AddRange(parameters);

        using var adapter = new SqlDataAdapter(command);
        var table = new DataTable();
        adapter.Fill(table);
        return table;
    }

    /// <summary>
    /// Executes INSERT/UPDATE/DELETE and returns affected row count.
    /// </summary>
    public int ExecuteNonQuery(string sql, params SqlParameter[] parameters)
    {
        using var connection = CreateConnection();
        using var command = new SqlCommand(sql, connection);
        command.Parameters.AddRange(parameters);
        connection.Open();
        return command.ExecuteNonQuery();
    }

    /// <summary>
    /// Executes a scalar query (e.g. COUNT, MAX, identity output).
    /// </summary>
    public object? ExecuteScalar(string sql, params SqlParameter[] parameters)
    {
        using var connection = CreateConnection();
        using var command = new SqlCommand(sql, connection);
        command.Parameters.AddRange(parameters);
        connection.Open();
        return command.ExecuteScalar();
    }

    /// <summary>
    /// Tests database connectivity.
    /// </summary>
    public bool TestConnection(out string message)
    {
        try
        {
            using var connection = CreateConnection();
            connection.Open();
            message = $"Connected to: {connection.Database} on {connection.DataSource}";
            return true;
        }
        catch (Exception ex)
        {
            message = ex.Message;
            return false;
        }
    }
}
