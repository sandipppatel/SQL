CREATE PROCEDURE [Beta_Usp_Career_Delete_CampaignContactListTxn]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 22nd July 2020
-- Description	: Inactive CampaignContactListTxn
-- =============================================
--@CampaignID            INT = 0,
@CampaignContactListID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             BEGIN TRANSACTION;
             UPDATE CampaignContactListTxn
               SET
                   IsActive = 0
             WHERE --CampaignID = @CampaignID AND
             CampaignContactListID = @CampaignContactListID;
             COMMIT TRANSACTION;
             SELECT 1;
         END TRY
         BEGIN CATCH
             IF @@ERROR <> 0
                 ROLLBACK TRANSACTION;
             EXEC dbo.Usperrorhandling;
             SELECT 0;
         END CATCH;
     END;

GO

