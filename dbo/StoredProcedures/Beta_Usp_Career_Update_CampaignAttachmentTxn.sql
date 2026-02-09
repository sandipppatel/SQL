CREATE PROCEDURE [Beta_Usp_Career_Update_CampaignAttachmentTxn]
-- =============================================
-- Author : Drashti Patel
-- Create date : 14th July 2020
-- Description : Update/ InActive CampaignAttachmentTxn
-- =============================================
-- Add the parameters for the stored procedure here	
@CampaignAttachmentID INT = 0,
@ModifiedBy          INT = 0
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             IF(@CampaignAttachmentID <> 0)
                 BEGIN
                     UPDATE [dbo].[CampaignAttachmentTxn]
                       SET
                           [IsActive] = 0,
                           [ModifiedDate] = GETDATE(),
                           [ModifiedBy] = @ModifiedBy
                     WHERE [CampaignAttachmentID] = @CampaignAttachmentID;
                 END;
             SELECT @CampaignAttachmentID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

