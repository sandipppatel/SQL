CREATE PROCEDURE [Beta_Usp_Career_Delete_SenderMaster]
-- =============================================
-- Author: Drashti Patel
-- Create date	: 4th June 2020
-- Description	: Delete SMTPSenderaster change it to inactive.
-- Execution    : Exec [Beta_Usp_Career_Delete_SenderMaster]
-- =============================================
@SenderID    INT = 0,
@ModifiedBy INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@SenderID <> 0)
                 BEGIN
                     UPDATE SenderMaster
                       SET
                           IsActive = 0,
                           ModifiedBy = @ModifiedBy,
                           ModifiedDate = GETDATE()
                     WHERE SenderID = @SenderID;
                 END;
             SELECT @SenderID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

