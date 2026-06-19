namespace MotorcycleShopApp.Models;

/// <summary>
/// Describes a database entity for generic CRUD operations.
/// </summary>
public class EntityDefinition
{
    public required string TableName { get; init; }
    public required string PrimaryKey { get; init; }
    public required string DisplayName { get; init; }
    public bool SupportsSoftDelete { get; init; } = true;
    public required List<FieldDefinition> Fields { get; init; }
}

public class FieldDefinition
{
    public required string Name { get; init; }
    public required string Label { get; init; }
    public required string SqlType { get; init; }
    public bool IsRequired { get; init; }
    public bool IsIdentity { get; init; }
    public bool IsReadOnlyOnUpdate { get; init; }
    public string? ForeignKeyTable { get; init; }
    public string? ForeignKeyDisplay { get; init; }
}
