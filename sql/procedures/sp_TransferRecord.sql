-- =============================================================================
-- sp_TransferRecord : move a record between tenants. Privileged op — requires
-- svc_admin and is audited.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE app.sp_TransferRecord
    @RecordId         BIGINT,
    @TargetTenantId   UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF USER_NAME() <> 'svc_admin' AND IS_MEMBER('db_owner') = 0
        THROW 51020, 'sp_TransferRecord requires svc_admin or db_owner.', 1;

    IF NOT EXISTS (SELECT 1 FROM app.Tenants WHERE TenantId = @TargetTenantId AND IsActive = 1)
        THROW 51021, 'Target tenant not found or inactive.', 1;

    BEGIN TRAN;
        DECLARE @SourceTenantId UNIQUEIDENTIFIER;

        -- Bypass RLS for cross-tenant read by elevating to db_owner-equivalent context
        EXEC sp_set_session_context @key = N'TenantId', @value = NULL;

        SELECT @SourceTenantId = TenantId
        FROM app.Records WITH (HOLDLOCK)
        WHERE RecordId = @RecordId;

        IF @SourceTenantId IS NULL
            THROW 51022, 'Record not found.', 1;

        UPDATE app.Records
        SET TenantId   = @TargetTenantId,
            UpdatedUtc = SYSUTCDATETIME()
        WHERE RecordId = @RecordId;

        INSERT INTO audit.RecordTransfers (RecordId, FromTenantId, ToTenantId, ActedBy, ActedAtUtc)
        VALUES (@RecordId, @SourceTenantId, @TargetTenantId, SUSER_SNAME(), SYSUTCDATETIME());
    COMMIT;
END
GO
