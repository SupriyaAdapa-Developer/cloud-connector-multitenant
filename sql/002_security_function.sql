-- =============================================================================
-- 002_security_function.sql : RLS predicate function
--
-- Returns 1 when the current SQL principal is mapped to the row's TenantId
-- (or the principal is the schema-binding bypass user used by stored procs).
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER FUNCTION sec.fn_TenantPredicate(@TenantId UNIQUEIDENTIFIER)
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN
    SELECT 1 AS allow
    WHERE
        -- 1. Tenant-scoped principals: must match the row's tenant
        EXISTS (
            SELECT 1
            FROM sec.UserMap m
            WHERE m.SqlPrincipal = SUSER_SNAME()
              AND m.TenantId    = @TenantId
        )
        -- 2. Trusted middleware: the connection has set SESSION_CONTEXT('TenantId')
        OR (
            CONVERT(UNIQUEIDENTIFIER, SESSION_CONTEXT(N'TenantId')) = @TenantId
        )
        -- 3. Bypass for db_owner / explicit svc_admin
        OR IS_MEMBER('db_owner') = 1
        OR USER_NAME() = 'svc_admin';
GO

PRINT '002_security_function.sql applied';
GO
