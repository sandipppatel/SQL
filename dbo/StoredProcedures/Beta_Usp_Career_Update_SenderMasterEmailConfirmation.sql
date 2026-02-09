CREATE PROCEDURE [Beta_Usp_Career_Update_SenderMasterEmailConfirmation]
-- =============================================
-- Author: Drashti Patel
-- Create date	: 5th June 2020
-- Description	: Update SMTPSenderaster change it to Confirmation.
-- Execution    : Exec [Beta_Usp_Career_Update_SenderMasterEmailConfirmation]
-- =============================================
@SenderID    INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@SenderID <> 0)
                 BEGIN
                     UPDATE SenderMaster
                       SET
                           IsConfirmed = 1,
                           ConfirmedDate = GETDATE()
                     WHERE SenderID = @SenderID;
                 END;
             SELECT @SenderID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

