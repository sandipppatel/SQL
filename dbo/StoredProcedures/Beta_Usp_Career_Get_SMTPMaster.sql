CREATE PROCEDURE [Beta_Usp_Career_Get_SMTPMaster]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 3rd June 2020
-- Description	: Get Record of dbo.SMTPMASTER
--Parameters	: Exec [Beta_Usp_Career_Get_SMTPMaster] 
-- =============================================
@SMTPID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT SMTPID,
                    ServerName,
				PortNumber,
                    IsSSLRequired,
                    IsActive
             FROM SMTPMaster WITH (NOLOCK)
             WHERE SMTPID = @SMTPID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

