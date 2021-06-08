-- =============================================================================
-- sp_AddRecord : insert a record under the caller's tenant.
-- RLS enforces TenantId on insert; we pull TenantId from SESSION_CONTEXT or
-- the user mapping.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE app.sp_AddRecord
    @Title       NVARCHAR(400),
    @Status      VARCHAR(24)    = 'open',
    @Amount      DECIMAL(18, 4) = NULL,
    @Metadata    NVARCHAR(MAX)  = NULL,
    @RecordId    BIGINT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @TenantId UNIQUEIDENTIFIER =
        COALESCE(
            CONVERT(UNIQUEIDENTIFIER, SESSION_CONTEXT(N'TenantId')),
            (SELECT TOP (1) TenantId FROM sec.UserMap WHERE SqlPrincipal = SUSER_SNAME())
        );

    IF @TenantId IS NULL
        THROW 51010, 'No tenant context — set SESSION_CONTEXT(''TenantId'') or map principal.', 1;

    IF @Metadata IS NOT NULL AND ISJSON(@Metadata) = 0
        THROW 51011, 'Metadata must be valid JSON.', 1;

    DECLARE @Checksum BINARY(32) =
        HASHBYTES('SHA2_256', CONCAT(@TenantId, '|', @Title, '|', ISNULL(@Amount, 0), '|', ISNULL(@Metadata, '')));

    INSERT INTO app.Records (TenantId, Title, Status, Amount, Metadata, Checksum)
    VALUES (@TenantId, @Title, @Status, @Amount, @Metadata, @Checksum);

    SET @RecordId = SCOPE_IDENTITY();
    SELECT @RecordId AS RecordId;
END
GO
