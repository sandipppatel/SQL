
CREATE PROCEDURE [dbo].[usp_USP_Career_IU_Replica_CampaignEmailSentMaster]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 24-09-2015
-- Description	: Insert Replica_EmailToCandidate generate FOR EMAIL SERVICE
-- 	Parameters	: Exec [usp_IU_Replica_EmailToCandidate] 
-- =============================================
-- Add the parameters for the stored procedure here		
@CampaignSentTxnID INT = 0
AS
     BEGIN
         BEGIN TRY
             IF(@CampaignSentTxnID IS NOT NULL
                OR @CampaignSentTxnID <> 0)
                 BEGIN
                     --Replica_CampaignSentTxn
                     SET IDENTITY_INSERT Replica_CampaignSentTxn ON;
                     INSERT INTO [dbo].[Replica_CampaignSentTxn]
                     ([CampaignSentTxnID],
                      [CampaignID],
                      [SentDateTime],
                      [IsProcessed],
                      [CampaignStatusID],
                      [CreatedBy],
                      [CreatedDate],
                      [IsActive]
                     )
                            SELECT [CampaignSentTxnID],
                                   [CampaignID],
                                   [SentDateTime],
                                   [IsProcessed],
                                   [CampaignStatusID],
                                   [CreatedBy],
                                   [CreatedDate],
                                   [IsActive]
                            FROM CampaignSentTxn WITH (NOLOCK)
                            WHERE [CampaignSentTxnID] = @CampaignSentTxnID;
                     SET IDENTITY_INSERT Replica_CampaignSentTxn OFF;

                     --Replica_CampaignEmailAttachmentTxn
                     SET IDENTITY_INSERT Replica_CampaignEmailAttachmentTxn ON;
                     INSERT INTO [dbo].[Replica_CampaignEmailAttachmentTxn]
                     ([CampaignEmailAttachmentID],
                      [CampaignSentTxnID],
                      [CampaignAttachmentID]
                     )
                            SELECT CampaignEmailAttachmentID,
                                   CampaignSentTxnID,
                                   CampaignAttachmentID
                            FROM CampaignEmailAttachmentTxn WITH (NOLOCK)
                            WHERE [CampaignSentTxnID] = @CampaignSentTxnID;
                     SET IDENTITY_INSERT Replica_CampaignEmailAttachmentTxn OFF;
		
                     --Replica_CampaignEmailSentMaster
                     SET IDENTITY_INSERT Replica_CampaignEmailSentMaster ON;
                     INSERT INTO [dbo].[Replica_CampaignEmailSentMaster]
                     ([CampaignEmailSentID],
                      [CampaignSentTxnID],
                      [CampaignContactID],
                      [EmailTo],
                      [EmailSubject],
                      [EmailBody],
                      [SentDate],
                      [SentBy],
                      [IsSent]
                     )
                            SELECT [CampaignEmailSentID],
                                   [CampaignSentTxnID],
                                   [CampaignContactID],
                                   [EmailTo],
                                   [EmailSubject],
                                   [EmailBody],
                                   [SentDate],
                                   [SentBy],
                                   0
                            FROM CampaignEmailSentMaster WITH (NOLOCK)
                            WHERE [CampaignSentTxnID] = @CampaignSentTxnID;
                     SET IDENTITY_INSERT Replica_CampaignEmailSentMaster OFF;
                     --END OF Replica_CampaignEmailSentMaster

                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

