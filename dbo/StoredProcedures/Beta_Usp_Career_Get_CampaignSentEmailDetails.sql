CREATE PROCEDURE [Beta_Usp_Career_Get_CampaignSentEmailDetails]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 29th Sep 2020
-- Description	: Get All Record of dbo.CampaignEmailSentMaster by CampaignID
--Parameters	: Exec [Beta_Usp_Career_GetAll_CampaignSentEmails] 2,10,4
-- =============================================
@campaignEmailSentID       TINYINT  = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 DECLARE @CampaignSentTxnID INT = 0;

			 SELECT @CampaignSentTxnID = CampaignSentTxnID FROM  CampaignEmailSentMaster WITH (NOLOCK) WHERE campaignEmailSentID = @campaignEmailSentID

				SELECT CampaignSentTxnID,
CampaignContactID,
EmailTo,
EmailSubject,
EmailBody,
SentDate,
SentDate FROM CampaignEmailSentMaster CESM WITH (NOLOCK)

				WHERE CESM.campaignEmailSentID = @campaignEmailSentID

                  SELECT CEAT.CampaignEmailAttachmentID, CAT.CampaignAttachmentID,
                   CAT.CampaignID,
                    CAT.AttachmentName,
                    CAT.AttachedDocument,
                    CAT.AttachmentExtension,
                    CAT.AttachmentType
                  FROM CampaignEmailAttachmentTxn CEAT WITH (NOLOCK)
				  INNER JOIN CampaignAttachmentTxn CAT  WITH (NOLOCK) ON CAT.CampaignAttachmentID = CEAT.CampaignAttachmentID
                  WHERE CEAT.CampaignSentTxnID = @CampaignSentTxnID
				  ORDER BY CEAT.CampaignEmailAttachmentID ASC
                 

         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

