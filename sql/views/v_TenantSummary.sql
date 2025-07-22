-- =============================================================================
-- v_TenantSummary : per-tenant rollup for the admin dashboard.
-- WITH SCHEMABINDING so it's eligible for indexed-view promotion.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW app.v_TenantSummary
WITH SCHEMABINDING
AS
SELECT
    t.TenantId,
    t.TenantCode,
    t.DisplayName,
    t.Plan,
    COUNT_BIG(r.RecordId)                                                AS RecordCount,
    SUM(CASE WHEN r.Status = 'open' THEN 1 ELSE 0 END)                   AS OpenCount,
    SUM(CASE WHEN r.Status = 'closed' THEN 1 ELSE 0 END)                 AS ClosedCount,
    ISNULL(SUM(r.Amount), 0)                                             AS TotalAmount,
    MAX(r.UpdatedUtc)                                                    AS LastActivityUtc
FROM app.Tenants t
LEFT JOIN app.Records r ON r.TenantId = t.TenantId
GROUP BY t.TenantId, t.TenantCode, t.DisplayName, t.Plan;
GO
