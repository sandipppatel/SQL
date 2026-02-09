CREATE PROCEDURE [Beta_Usp_Career_Delete_SMTPMaster]
-- =============================================
-- Author: Drashti Patel
-- Create date	: 3rd June 2020
-- Description	: Delete SMTPMaster change it to inactive.
-- Execution    : Exec [Beta_Usp_Career_Delete_SMTPMaster]
-- =============================================
@SMTPID     INT = 0,
@ModifiedBy INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@SMTPID <> 0)
                 BEGIN
                     UPDATE SMTPMaster
                       SET
                           IsActive = 0,
                           ModifiedBy = @ModifiedBy,
                           ModifiedDate = GETDATE()
                     WHERE SMTPID = @SMTPID;

				 --InActive Dependent Senders also
				 UPDATE SenderMaster
                       SET
                           IsActive = 0,
                           ModifiedBy = @ModifiedBy,
                           ModifiedDate = GETDATE()
                     WHERE SMTPID = @SMTPID;
                 END;
             SELECT @SMTPID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

