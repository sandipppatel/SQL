CREATE PROCEDURE [Beta_Usp_Career_Delete_CampaignMaster]
-- =============================================
-- Author: Drashti Patel
-- Create date	: 7tg June 2020
-- Description	: Delete FooterTemplateMaster change it to inactive.
-- Execution    : Exec [Beta_Usp_Career_Delete_FooterTemplateMaster]
-- =============================================
@CampaignID INT = 0,
@ModifiedBy INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@CampaignID <> 0)
                 BEGIN
                     UPDATE CampaignMaster
                       SET
                           IsActive = 0
                     --ModifiedBy = @ModifiedBy,
                     --ModifiedDate = GETDATE()
                     WHERE CampaignID = @CampaignID;
                 END;
             SELECT @CampaignID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

