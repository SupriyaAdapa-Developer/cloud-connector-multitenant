-- 001_schema.sql v2.2 — final schema with Plan, IsActive, Metadata, Checksum
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'app')   EXEC ('CREATE SCHEMA app');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'sec')   EXEC ('CREATE SCHEMA sec');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'audit') EXEC ('CREATE SCHEMA audit');
GO

IF OBJECT_ID('app.Tenants', 'U') IS NULL
BEGIN
    CREATE TABLE app.Tenants (
        TenantId    UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_Tenants_Id DEFAULT NEWID(),
        TenantCode  VARCHAR(32)      NOT NULL,
        DisplayName NVARCHAR(200)    NOT NULL,
        Plan        VARCHAR(16)      NOT NULL CONSTRAINT DF_Tenants_Plan DEFAULT 'free',
        IsActive    BIT              NOT NULL CONSTRAINT DF_Tenants_Active DEFAULT 1,
        CreatedUtc  DATETIME2(3)     NOT NULL CONSTRAINT DF_Tenants_Created DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_Tenants PRIMARY KEY CLUSTERED (TenantId),
        CONSTRAINT UQ_Tenants_Code UNIQUE (TenantCode),
        CONSTRAINT CK_Tenants_Plan CHECK (Plan IN ('free','pro','enterprise'))
    );
END
GO

IF OBJECT_ID('app.Users', 'U') IS NULL
BEGIN
    CREATE TABLE app.Users (
        UserId   UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_Users_Id DEFAULT NEWID(),
        TenantId UNIQUEIDENTIFIER NOT NULL,
        Email    NVARCHAR(320)    NOT NULL,
        Role     VARCHAR(16)      NOT NULL CONSTRAINT DF_Users_Role DEFAULT 'member',
        CreatedUtc DATETIME2(3)   NOT NULL CONSTRAINT DF_Users_Created DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_Users PRIMARY KEY CLUSTERED (UserId),
        CONSTRAINT FK_Users_Tenant FOREIGN KEY (TenantId) REFERENCES app.Tenants(TenantId),
        CONSTRAINT UQ_Users_Tenant_Email UNIQUE (TenantId, Email),
        CONSTRAINT CK_Users_Role CHECK (Role IN ('owner','admin','member','viewer'))
    );
END
GO

IF OBJECT_ID('app.Records', 'U') IS NULL
BEGIN
    CREATE TABLE app.Records (
        RecordId BIGINT IDENTITY(1,1) NOT NULL,
        TenantId UNIQUEIDENTIFIER NOT NULL,
        Title    NVARCHAR(400)    NOT NULL,
        Status   VARCHAR(24)      NOT NULL CONSTRAINT DF_Records_Status DEFAULT 'open',
        Amount   DECIMAL(18, 4)   NULL,
        Metadata NVARCHAR(MAX)    NULL CONSTRAINT CK_Records_Metadata_Json
                                       CHECK (Metadata IS NULL OR ISJSON(Metadata) = 1),
        Checksum BINARY(32)       NULL,
        CreatedUtc DATETIME2(3)   NOT NULL CONSTRAINT DF_Records_Created DEFAULT SYSUTCDATETIME(),
        UpdatedUtc DATETIME2(3)   NOT NULL CONSTRAINT DF_Records_Updated DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_Records PRIMARY KEY CLUSTERED (RecordId),
        CONSTRAINT FK_Records_Tenant FOREIGN KEY (TenantId) REFERENCES app.Tenants(TenantId)
    );
END
GO

IF OBJECT_ID('sec.UserMap', 'U') IS NULL
BEGIN
    CREATE TABLE sec.UserMap (
        SqlPrincipal SYSNAME NOT NULL,
        TenantId UNIQUEIDENTIFIER NOT NULL,
        CONSTRAINT PK_UserMap PRIMARY KEY CLUSTERED (SqlPrincipal),
        CONSTRAINT FK_UserMap_Tenant FOREIGN KEY (TenantId) REFERENCES app.Tenants(TenantId)
    );
END
GO
PRINT '001_schema.sql applied';
GO
