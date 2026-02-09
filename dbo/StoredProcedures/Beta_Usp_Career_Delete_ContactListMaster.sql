CREATE PROCEDURE [Beta_Usp_Career_Delete_ContactListMaster]
-- =============================================
-- Author: Drashti Patel
-- Create date	: 13th June 2020
-- Description	: Delete ContactListMaster change it to inactive.
-- Execution    : Exec [Beta_Usp_Career_Delete_ContactListMaster]
-- =============================================
@ContactListID INT = 0,
@ModifiedBy    INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@ContactListID <> 0)
                 BEGIN
                     UPDATE ContactListMaster
                       SET
                           IsActive = 0,
                           ModifiedBy = @ModifiedBy,
                           ModifiedDate = GETDATE()
                     WHERE ContactListID = @ContactListID;
                 END;
             SELECT @ContactListID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

