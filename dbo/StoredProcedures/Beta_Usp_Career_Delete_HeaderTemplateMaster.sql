CREATE PROCEDURE [Beta_Usp_Career_Delete_HeaderTemplateMaster]
-- =============================================
-- Author: Drashti Patel
-- Create date	: 3rd June 2020
-- Description	: Delete HeaderTemplateMaster change it to inactive.
-- Execution    : Exec [Beta_Usp_Career_Delete_HeaderTemplateMaster]
-- =============================================
@HeaderTemplateID INT = 0,
@ModifiedBy       INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@HeaderTemplateID <> 0)
                 BEGIN
                     UPDATE HeaderTemplateMaster
                       SET
                           IsActive = 0,
                           ModifiedBy = @ModifiedBy,
                           ModifiedDate = GETDATE()
                     WHERE HeaderTemplateID = @HeaderTemplateID;
                 END;
             SELECT @HeaderTemplateID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

