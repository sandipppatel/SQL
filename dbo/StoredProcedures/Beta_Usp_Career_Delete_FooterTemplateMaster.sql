
CREATE PROCEDURE [Beta_Usp_Career_Delete_FooterTemplateMaster]
-- =============================================
-- Author: Drashti Patel
-- Create date	: 7tg June 2020
-- Description	: Delete FooterTemplateMaster change it to inactive.
-- Execution    : Exec [Beta_Usp_Career_Delete_FooterTemplateMaster]
-- =============================================
@FooterTemplateID INT = 0,
@ModifiedBy       INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@FooterTemplateID <> 0)
                 BEGIN
                     UPDATE FooterTemplateMaster
                       SET
                           IsActive = 0,
                           ModifiedBy = @ModifiedBy,
                           ModifiedDate = GETDATE()
                     WHERE FooterTemplateID = @FooterTemplateID;
                 END;
             SELECT @FooterTemplateID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

