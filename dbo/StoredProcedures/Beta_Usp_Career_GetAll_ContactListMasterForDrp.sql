CREATE PROCEDURE [Beta_Usp_Career_GetAll_ContactListMasterForDrp]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 8th July 2020
-- Description	: Get All Record of dbo.ContactListMaster for drp
--Parameters	: Exec [Beta_Usp_Career_GetAll_ContactListMasterForDrp] 3
-- =============================================

@CampaignID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
		   
/*DECLARE @IncludeInActive BIT = 0;

		   IF(@CampaignID >0)
		   BEGIN
			 DECLARE @currentID INT = 0

			 SELECT * from ContactListMaster WITH (NOLOCK) WHERE  
		   END*/

             SELECT ContactListID,
                    (ContactListName+' ('+ISNULL(CAST(
                                                     (
                                                         SELECT COUNT(1)
                                                         FROM ContactMaster WITH (NOLOCK)
                                                         WHERE ContactListID = CLM.ContactListID
                                                               AND IsActive = 1
                                                     ) AS VARCHAR(5)), 0)+' Contacts)') AS ContactListName,
                    IsActive
             FROM ContactListMaster CLM WITH (NOLOCK)
             WHERE CLM.IsActive = 1
                   AND
             (
                 SELECT COUNT(1)
                 FROM ContactMaster WITH (NOLOCK)
                 WHERE ContactListID = CLM.ContactListID
             ) > 0
                   AND ContactListID NOT IN
             (
                 SELECT ContactListID
                 FROM CampaignContactListTxn WITH (NOLOCK)
                 WHERE CampaignID = @CampaignID
                       AND IsActive = 1
             )
             ORDER BY CLM.ContactListName ASC;
             
             /*((@IncludeInActive = 0 AND IsActive = 1 ) OR (@IncludeInActive = 1 AND 1 =1))*/

         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

