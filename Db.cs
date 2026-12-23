using System.Configuration;
using Microsoft.Data.SqlClient;
using System.Data;

namespace CyberAcademy;

internal static class Db
{
    private static string ConnectionString
    {
        get
        {
            var value = ConfigurationManager.ConnectionStrings["CyberAcademyDb"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(value))
                throw new InvalidOperationException("Connection string 'CyberAcademyDb' was not found in App.config.");
            return value;
        }
    }

    public static DataTable Query(string sql, params SqlParameter[] parameters)
    {
        using var connection = new SqlConnection(ConnectionString);
        using var command = new SqlCommand(sql, connection);
        command.Parameters.AddRange(parameters);
        using var adapter = new SqlDataAdapter(command);
        var table = new DataTable();
        adapter.Fill(table);
        return table;
    }

    public static int ExecuteProcedure(string procedure, params SqlParameter[] parameters)
    {
        using var connection = new SqlConnection(ConnectionString);
        using var command = new SqlCommand(procedure, connection) { CommandType = CommandType.StoredProcedure };
        command.Parameters.AddRange(parameters);
        connection.Open();
        return command.ExecuteNonQuery();
    }

    public static DataTable ExecuteProcedureTable(string procedure, params SqlParameter[] parameters)
    {
        using var connection = new SqlConnection(ConnectionString);
        using var command = new SqlCommand(procedure, connection) { CommandType = CommandType.StoredProcedure };
        command.Parameters.AddRange(parameters);
        using var adapter = new SqlDataAdapter(command);
        var table = new DataTable();
        adapter.Fill(table);
        return table;
    }
}
