CREATE PROCEDURE [Beta_Usp_Career_Delete_ContactMaster]
-- =============================================
-- Author: Drashti Patel
-- Create date	: 13th June 2020
-- Description	: Delete Contact change it to inactive.
-- Execution    : Exec [Beta_Usp_Career_Delete_Contact]
-- =============================================
@ContactID  INT = 0,
@ModifiedBy INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@ContactID <> 0)
                 BEGIN
                     UPDATE ContactMaster
                       SET
                           IsActive = 0,
                           ModifiedBy = @ModifiedBy,
                           ModifiedDate = GETDATE()
                     WHERE ContactID = @ContactID;
                 END;
             SELECT @ContactID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

