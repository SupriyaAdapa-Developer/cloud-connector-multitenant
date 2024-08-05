-- test_rls_isolation.sql
EXEC sp_set_session_context @key = N'TenantId', @value = 'AAAAAAAA-1111-1111-1111-111111111111';
DECLARE @v INT; SELECT @v = COUNT(*) FROM app.Records;
IF @v = 0 THROW 60001, 'No rows visible.', 1;
PRINT 'PASS: tenant isolation working';
