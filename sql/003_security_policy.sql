-- =============================================================================
-- 003_security_policy.sql : SECURITY POLICY binding the RLS predicate to tables
--
-- FILTER predicate hides rows from SELECT/UPDATE/DELETE.
-- BLOCK predicates prevent INSERT/UPDATE that would change a row out of tenant.
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF EXISTS (SELECT 1 FROM sys.security_policies WHERE name = 'TenantIsolation')
    DROP SECURITY POLICY sec.TenantIsolation;
GO

CREATE SECURITY POLICY sec.TenantIsolation
    ADD FILTER  PREDICATE sec.fn_TenantPredicate(TenantId) ON app.Records,
    ADD BLOCK   PREDICATE sec.fn_TenantPredicate(TenantId) ON app.Records AFTER INSERT,
    ADD BLOCK   PREDICATE sec.fn_TenantPredicate(TenantId) ON app.Records AFTER UPDATE,
    ADD BLOCK   PREDICATE sec.fn_TenantPredicate(TenantId) ON app.Records BEFORE UPDATE,
    ADD BLOCK   PREDICATE sec.fn_TenantPredicate(TenantId) ON app.Records BEFORE DELETE,
    ADD FILTER  PREDICATE sec.fn_TenantPredicate(TenantId) ON app.Users,
    ADD BLOCK   PREDICATE sec.fn_TenantPredicate(TenantId) ON app.Users AFTER INSERT
WITH (STATE = ON);
GO

PRINT '003_security_policy.sql applied (RLS active)';
GO
