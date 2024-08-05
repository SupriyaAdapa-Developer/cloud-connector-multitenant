-- test_cross_tenant_blocked.sql
EXEC sp_set_session_context @key = N'TenantId', @value = 'AAAAAAAA-1111-1111-1111-111111111111';
BEGIN TRY
    INSERT INTO app.Records (TenantId, Title)
    VALUES ('BBBBBBBB-2222-2222-2222-222222222222', 'malicious');
    THROW 60010, 'BLOCK predicate broken', 1;
END TRY BEGIN CATCH
    IF ERROR_NUMBER() = 60010 THROW;
    PRINT 'PASS: cross-tenant insert blocked';
END CATCH;
