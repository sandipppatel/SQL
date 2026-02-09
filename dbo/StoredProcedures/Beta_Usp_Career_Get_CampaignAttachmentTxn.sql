CREATE PROCEDURE [Beta_Usp_Career_Get_CampaignAttachmentTxn]
-- =============================================
-- Author : Drashti Patel
-- Create date : 13th July 2020
-- Description : Select CampaignAttachmentTxn
-- =============================================
-- Add the parameters for the stored procedure here	
@CampaignAttachmentID INT = 0
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             SELECT CampaignAttachmentID,
                    CampaignID,
                    AttachmentName,
                    AttachedDocument,
                    AttachmentExtension,
                    AttachmentType
             FROM CampaignAttachmentTxn WITH (NOLOCK)
             WHERE CampaignAttachmentID = @CampaignAttachmentID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

