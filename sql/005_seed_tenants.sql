-- =============================================================================
-- 005_seed_tenants.sql : sample tenants + users for the demo
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Disable RLS for seeding (must run as db_owner anyway)
ALTER SECURITY POLICY sec.TenantIsolation WITH (STATE = OFF);
GO

DECLARE @t1 UNIQUEIDENTIFIER = 'AAAAAAAA-1111-1111-1111-111111111111';
DECLARE @t2 UNIQUEIDENTIFIER = 'BBBBBBBB-2222-2222-2222-222222222222';
DECLARE @t3 UNIQUEIDENTIFIER = 'CCCCCCCC-3333-3333-3333-333333333333';
DECLARE @t4 UNIQUEIDENTIFIER = 'DDDDDDDD-4444-4444-4444-444444444444';

MERGE app.Tenants AS T
USING (VALUES
    (@t1, 'tenant-a', 'Tenant A — Acme Logistics',  'enterprise'),
    (@t2, 'tenant-b', 'Tenant B — BlueSpark SaaS',  'pro'),
    (@t3, 'tenant-c', 'Tenant C — Citrine Health',  'enterprise'),
    (@t4, 'tenant-d', 'Tenant D — Delta Studios',   'free')
) AS S (TenantId, TenantCode, DisplayName, Plan)
ON T.TenantId = S.TenantId
WHEN NOT MATCHED THEN
    INSERT (TenantId, TenantCode, DisplayName, Plan)
    VALUES (S.TenantId, S.TenantCode, S.DisplayName, S.Plan);

-- A few records per tenant
MERGE app.Records AS R
USING (VALUES
    (@t1, 'Acme — Q1 logistics review',     'open',     12500.00),
    (@t1, 'Acme — fleet onboarding',         'closed',  84000.00),
    (@t2, 'BlueSpark — billing migration',   'open',    32000.00),
    (@t3, 'Citrine — FDA audit prep',        'open',  120000.00),
    (@t3, 'Citrine — clinic rollout',        'open',   54000.00),
    (@t4, 'Delta — landing-page rebuild',    'closed',   4800.00)
) AS S (TenantId, Title, Status, Amount)
ON 1 = 0
WHEN NOT MATCHED THEN
    INSERT (TenantId, Title, Status, Amount)
    VALUES (S.TenantId, S.Title, S.Status, S.Amount);

ALTER SECURITY POLICY sec.TenantIsolation WITH (STATE = ON);
PRINT '005_seed_tenants.sql applied';
GO
