CREATE PROCEDURE [Beta_Usp_Career_IU_CampaignContactListTxn]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 22nd July 2020
-- Description	: Insert into CampaignContactListTxn using table type 
-- =============================================
@CampaignID             INT                    = 0,
@CreatedOrModifiedBy    INT                    = 0,
@CampaignContactTxnType CAMPAIGNCONTACTTXNTYPE READONLY
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             BEGIN TRANSACTION;
             /*IF(
               (
                   SELECT COUNT(1)
                   FROM CampaignContactListTxn WITH (NOLOCK)
                   WHERE CampaignID = @CampaignID
               ) > 0)
                 BEGIN
                     UPDATE CampaignContactTxn
                       SET
                           IsActive = 0
                     WHERE CampaignID = @CampaignID;
                 END;*/

             IF(EXISTS
               (
                   SELECT 1
                   FROM @CampaignContactTxnType
               )
                AND @CampaignID > 0)
                 BEGIN
                     INSERT INTO [dbo].[CampaignContactListTxn]
                     ([CampaignID],
                      [ContactListID],
                      [CreatedDate],
                      [CreatedBy],
                      [IsActive]
                     )
                            SELECT @CampaignID,
                                   ContactID,
                                   GETDATE(),
                                   @CreatedOrModifiedBy,
                                   1
                            FROM @CampaignContactTxnType;
                 END;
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

