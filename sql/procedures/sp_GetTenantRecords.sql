-- =============================================================================
-- sp_GetTenantRecords : list records visible to the caller (RLS does the work).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE app.sp_GetTenantRecords
    @Status   VARCHAR(24) = NULL,
    @Top      INT         = 100
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (@Top)
        r.RecordId,
        r.TenantId,
        r.Title,
        r.Status,
        r.Amount,
        r.Metadata,
        r.UpdatedUtc
    FROM app.Records r
    WHERE (@Status IS NULL OR r.Status = @Status)
    ORDER BY r.UpdatedUtc DESC;
END
GO
