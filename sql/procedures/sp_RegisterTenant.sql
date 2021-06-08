-- =============================================================================
-- sp_RegisterTenant : create a new tenant + map their SQL principal
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE app.sp_RegisterTenant
    @TenantCode      VARCHAR(32),
    @DisplayName     NVARCHAR(200),
    @Plan            VARCHAR(16)      = 'free',
    @SqlPrincipal    SYSNAME          = NULL,
    @TenantId        UNIQUEIDENTIFIER OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @TenantCode IS NULL OR LEN(@TenantCode) = 0
        THROW 51001, 'TenantCode is required.', 1;

    IF EXISTS (SELECT 1 FROM app.Tenants WHERE TenantCode = @TenantCode)
        THROW 51002, 'TenantCode already exists.', 1;

    BEGIN TRAN;
        SET @TenantId = NEWID();

        INSERT INTO app.Tenants (TenantId, TenantCode, DisplayName, Plan)
        VALUES (@TenantId, @TenantCode, @DisplayName, @Plan);

        IF @SqlPrincipal IS NOT NULL
            INSERT INTO sec.UserMap (SqlPrincipal, TenantId)
            VALUES (@SqlPrincipal, @TenantId);
    COMMIT;

    SELECT @TenantId AS TenantId;
END
GO
