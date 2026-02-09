CREATE PROCEDURE [Beta_Usp_Career_Get_CampaignContactTxn]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 10th July 2020
-- Description	: Select from CampaignContactTxn by CampaignID
-- =============================================
@CampaignID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT CCT.CampaignContactID,
                    CCT.CampaignID,
                    CCT.ContactID,
				CM.FirstName,
				CM.LastName,
				CM.Email
             FROM CampaignContactTxn CCT WITH (NOLOCK)
                  INNER JOIN ContactMaster CM WITH (NOLOCK) ON CM.COntactID = CCT.ContactID
             WHERE CCT.CampaignID = @CampaignID
                   AND CCT.IsActive = 1;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             IF @@ERROR <> 0
                 ROLLBACK TRANSACTION;
             EXEC dbo.Usperrorhandling;
             SELECT 0;
         END CATCH;
     END;

GO

