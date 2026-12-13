CREATE TABLE IF NOT EXISTS dbo.db_job_history(id int IDENTITY PRIMARY KEY,job_name sysname,run_status nvarchar(50),run_date datetime2 DEFAULT SYSUTCDATETIME(),duration_seconds int,error_message nvarchar(max));
CREATE OR ALTER PROC dbo.usp_report_health
AS
SELECT SYSUTCDATETIME() AS as_of,
       DB_NAME() AS database_name,
       OBJECT_ID('dbo.tenants') AS tenants_ok,
       OBJECT_ID('dbo.users') AS users_ok,
       OBJECT_ID('dbo.conversations') AS conversations_ok;
GO
CREATE OR ALTER PROC dbo.usp_db_mail
@recipients nvarchar(500),@subject nvarchar(255),@body nvarchar(max)
AS
EXEC msdb.dbo.sp_send_dbmail
  @profile_name = N'MostaaDBA',
  @recipients = @recipients,
  @subject = @subject,
  @body = @body;
GO
CREATE OR ALTER PROC dbo.usp_audit_log
@tenant_id uniqueidentifier,@actor_user_id uniqueidentifier,@action nvarchar(100),
@Entity_type nvarchar(100),@entity_id nvarchar(200),@details_json nvarchar(max)
AS
INSERT dbo.audit_logs(tenant_id,actor_user_id,action,entity_type,entity_id,details_json)
VALUES(@tenant_id,@actor_user_id,@action,@entity_type,@entity_id,@details_json);
GO
