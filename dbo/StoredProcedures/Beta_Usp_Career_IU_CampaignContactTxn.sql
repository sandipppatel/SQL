
CREATE PROCEDURE [Beta_Usp_Career_IU_CampaignContactTxn]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 9th July 2020
-- Description	: Insert into CampaignContactTxn 
-- =============================================
@CampaignID          INT = 0,
@CreatedOrModifiedBy INT = 0
--@CampaignContactTxnType CAMPAIGNCONTACTTXNTYPE READONLY
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             BEGIN TRANSACTION;
             DECLARE @count INT= 0;
             SELECT @count = COUNT(1)
             FROM CampaignContactListTxn CCLT WITH (NOLOCK)
                  INNER JOIN ContactMaster CM WITH (NOLOCK) ON CM.ContactListID = CCLT.ContactListID
             WHERE CampaignID = @CampaignID
                   AND CCLT.IsActive = 1
                   AND CM.IsActive = 1;
             IF(@CampaignID > 0
                AND @CreatedOrModifiedBy > 0
                AND
               (
                   SELECT COUNT(1)
                   FROM CampaignContactListTxn CCLT WITH (NOLOCK)
                        INNER JOIN ContactMaster CM WITH (NOLOCK) ON CM.ContactListID = CCLT.ContactListID
                   WHERE CampaignID = @CampaignID
                         AND CCLT.IsActive = 1
                         AND CM.IsActive = 1
               ) > 0)
                 BEGIN
                     INSERT INTO [dbo].[CampaignContactTxn]
                     ([CampaignID],
                      [ContactID],
                      [CreatedDate],
                      [CreatedBy],
                      [IsActive]
                     )
                            SELECT @CampaignID,
                                   ContactID,
                                   GETDATE(),
                                   @CreatedOrModifiedBy,
                                   1
                            FROM CampaignContactListTxn CCLT WITH (NOLOCK)
                                 INNER JOIN ContactMaster CM WITH (NOLOCK) ON CM.ContactListID = CCLT.ContactListID
                            WHERE CampaignID = @CampaignID
                                  AND CCLT.IsActive = 1
                                  AND CM.IsActive = 1
                                  AND CM.ContactID NOT IN
                            (
                                SELECT ContactID
                                FROM CampaignContactTxn CCT WITH (NOLOCK)
                                WHERE CCT.IsActive = 1
                                      AND CCT.CampaignID = @CampaignID
                                      AND CCT.ContactID = CM.ContactID
                                      AND CM.ContactListID = CCLT.ContactListID
                            )
							AND CM.Email NOT IN(select Email from CampaignUnsubscribe CU WITH (NOLOCK) 
INNER JOIN ContactMaster CMM WITH (NOLOCK) ON CMM.ContactID = CU.ContactID );

                     --SELECT @CampaignID,
                     --       ContactID,
                     --       GETDATE(),
                     --       @CreatedOrModifiedBy,
                     --       1
                     --FROM @CampaignContactTxnType;

                     SELECT @count;
                 END;
             ELSE
                 BEGIN
                     SELECT 0;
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

