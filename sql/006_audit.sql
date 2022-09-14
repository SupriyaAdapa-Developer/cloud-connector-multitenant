-- =============================================================================
-- 006_audit.sql : append-only audit tables
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('audit.RecordTransfers', 'U') IS NULL
BEGIN
    CREATE TABLE audit.RecordTransfers (
        AuditId         BIGINT IDENTITY(1, 1) NOT NULL,
        RecordId        BIGINT NOT NULL,
        FromTenantId    UNIQUEIDENTIFIER NOT NULL,
        ToTenantId      UNIQUEIDENTIFIER NOT NULL,
        ActedBy         SYSNAME NOT NULL,
        ActedAtUtc      DATETIME2(3) NOT NULL,
        CONSTRAINT PK_AuditRecordTransfers PRIMARY KEY CLUSTERED (AuditId)
    );
END
GO

PRINT '006_audit.sql applied';
GO
