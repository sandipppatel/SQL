CREATE PROCEDURE [Beta_Usp_Career_Get_CampaignContactListTxn]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 22nd July 2020
-- Description	: Select from CampaignContactListTxn by CampaignID
-- =============================================
@CampaignID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT CCLT.CampaignContactListID,
                    CCLT.CampaignID,
                    CCLT.ContactListID,
                    -- CLM.ContactListName,
                    (ContactListName+' ('+ISNULL(CAST(
                                                     (
                                                         SELECT COUNT(1)
                                                         FROM ContactMaster WITH (NOLOCK)
                                                         WHERE ContactListID = CLM.ContactListID
                                                               AND IsActive = 1
                                                     ) AS VARCHAR(5)), 0)+' Contacts)') AS ContactListName
             FROM CampaignContactListTxn CCLT WITH (NOLOCK)
                  INNER JOIN ContactListMaster CLM WITH (NOLOCK) ON CLM.ContactListID = CCLT.ContactListID
             WHERE CCLT.CampaignID = @CampaignID
                   AND CCLT.IsActive = 1;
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

