CREATE PROCEDURE [Beta_Usp_Career_Get_CampaignMaster]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 11th June 2020
-- Description	: Get Record of dbo.CampaignMaster
--Parameters	: Exec [Beta_Usp_Career_Get_CampaignMaster] 
-- =============================================
@CampaignID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT [CampaignID],
                    [CampaignName],
                    [CampaignSubject],
                    [SenderID],
            
/* (
                 SELECT TOP (1) CSM.CampaignStatusID
                 FROM CampaignStatusLog CSL WITH (NOLOCK)
                      INNER JOIN CampaignStatusMaster CSM WITH (NOLOCK) ON CSM.CampaignStatusID = CSL.CampaignStatusID
                 WHERE CSL.CampaignID = @CampaignID
                 ORDER BY CSL.ModifiedDate DESC
             ) AS CampaignStatusID,*/

             (
                 SELECT TOP (1) CampaignStatusID
                 FROM CampaignActivityLog CAL WITH (NOLOCK)
                      INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = CAL.ModifiedBy
                 WHERE CAL.CampaignID = CM.CampaignID
                 ORDER BY CAL.ModifiedDate DESC
             ) AS CampaignStatusID,
                    [HeaderTemplateID],
                    [FooterTemplateID],
                    [IsIncludeUnsubscribeLink],
                    [IsIncludeReaccuring],
                    --[CampaignBody],
                    [IsActive],
                    [CampaignBody],
             (
                 SELECT HeaderTemplate
                 FROM HeaderTemplateMaster WITH (NOLOCK) 
                 WHERE HeaderTemplateID = CM.HeaderTemplateID
             ) AS HeaderBody,
             (
                 SELECT FooterTemplate
                 FROM FooterTemplateMaster WITH (NOLOCK) 
                 WHERE FooterTemplateID = CM.FooterTemplateID
             ) AS FooterBody,
			 (SELECT COUNT(1) FROM CampaignContactListTxn WITH (NOLOCK) WHERE CampaignID = @CampaignID) AS ContactListCount
             FROM [dbo].[CampaignMaster] CM WITH (NOLOCK)
             WHERE CampaignID = @CampaignID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

