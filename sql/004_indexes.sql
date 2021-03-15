-- 004_indexes.sql : nonclustered indexes
CREATE NONCLUSTERED INDEX IX_Records_Tenant ON app.Records (TenantId);
CREATE NONCLUSTERED INDEX IX_Users_Tenant   ON app.Users   (TenantId);
GO
