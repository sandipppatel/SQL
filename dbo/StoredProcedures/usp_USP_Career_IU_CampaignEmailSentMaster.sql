CREATE PROCEDURE [usp_USP_Career_IU_CampaignEmailSentMaster]
-- =============================================
-- Author		: DRASHTI PATEL
-- Create date	: 27th July 2020
-- Description	: Insert CampaignEmailSentMaster generate FOR EMAIL SERVICE
-- 	Parameters	: Exec [usp_IU_Career_CampaignEmailSentMaster] --usp_USP_Career_IU_Replica_CampaignEmailSentMaster
-- =============================================
-- Add the parameters for the stored procedure here		
@CampaignID        INT               = NULL,
@CreatedBy         INT               = 0,
@CamapignScheduleTxnForServiceID INT = 0,
@CampaignEmailType CAMPAIGNEMAILTYPE READONLY
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             -- BEGIN TRANSACTION;
             IF(EXISTS
               (
                   SELECT 1
                   FROM @CampaignEmailType
               )
                AND @CampaignID > 0)
                 BEGIN
                     DECLARE @Counter INT;
                     SET @Counter = 0;

                     -- Insert into CampaignSentTxn
                     DECLARE @CampaignSentTxnID INT= 0, @CampaignSentDate DATETIME= GETDATE();
                     INSERT INTO [dbo].[CampaignSentTxn]
                     ([CampaignID],
                      [SentDateTime],
                      [IsProcessed],
                      [CampaignStatusID],
                      [CreatedBy],
                      [CreatedDate],
                      [IsActive]
                     )
                     VALUES
                     (@CampaignID,
                      @CampaignSentDate,
                      0,
                      3,
                      @CreatedBy,
                      GETDATE(),
                      1
                     );
                     SET @CampaignSentTxnID = IDENT_CURRENT('CampaignSentTxn');
                     IF(@CampaignSentTxnID > 0)
                         BEGIN
							--campaign Activity log
							INSERT INTO [dbo].[CampaignActivityLog]
							([CampaignID],
							[CampaignStatusID],
							[ModifiedDate],
							[ModifiedBy]
							)
							VALUES
							(@CampaignID,
							 3,
                             GETDATE(),
							 @CreatedBy
							);


                             --make entry to StatusEmail log to put it in running mode
                             INSERT INTO [dbo].[CampaignStatusLog]
                             ([CampaignID],
                              [CampaignStatusID],
                              [ModifiedDate],
                              [ModifiedBy]
                             )
                             VALUES
                             (@CampaignID,
                              3,
                              GETDATE(),
                              @CreatedBy
                             );

                             -- Insert into CampaignEmailAttachmentTxn
                             INSERT INTO [dbo].[CampaignEmailAttachmentTxn]
                             ([CampaignSentTxnID],
                              [CampaignAttachmentID]
                             )
                                    SELECT @CampaignSentTxnID,
                                           CampaignAttachmentID
                                    FROM CampaignAttachmentTxn WITH (NOLOCK)
                                    WHERE CampaignID = @CampaignID
                                          AND IsActive = 1;
                             WHILE(@Counter <
                                  (
                                      SELECT COUNT(1)
                                      FROM @CampaignEmailType
                                  ))
                                 BEGIN
                                     DECLARE @CampaignContactID INT= 0, @EmailTo VARCHAR(MAX)= NULL, @EmailSubject VARCHAR(MAX)= NULL, @EmailBody VARCHAR(MAX)= NULL;
                                     --Select one by one each record to do entry in tables
                                     SELECT @CampaignContactID = CampaignContactID,
                                            @EmailTo = EmailTo,
                                            @EmailSubject = EmailSubject,
                                            @EmailBody = EmailBody
                                     FROM @CampaignEmailType
                                     WHERE RowID = @Counter;
                                     

									 IF(NOT EXISTS(SELECT 1 FROM CampaignUnsubscribe WITH (NOLOCK) WHERE ContactID = (SELECT ContactID FROM CampaignContactTxn WITH (NOLOCK) WHERE CampaignContactID = @CampaignContactID)))
									 BEGIN
										--Insert into CampaignEmailSentMaster
										INSERT INTO [dbo].[CampaignEmailSentMaster]
										([CampaignSentTxnID],
										 [CampaignContactID],
										 [EmailTo],
										 [EmailSubject],
										 [EmailBody],
										 [SentDate],
										 [SentBy]
										)
										VALUES
										(@CampaignSentTxnID,
										 @CampaignContactID,
										 @EmailTo,
										 @EmailSubject,
										 @EmailBody,
										 @CampaignSentDate,
										 @CreatedBy
										);
										--Entry into replica table
									 END;
                                     SET @Counter = @Counter + 1;
                                 END;

                             --		   IF(@IsInstantMail=0)
                             --BEGIN
                             EXEC usp_USP_Career_IU_Replica_CampaignEmailSentMaster
                                  @CampaignSentTxnID;
                             --END
                         END;

					 IF(@CamapignScheduleTxnForServiceID >0)
					 BEGIN
						UPDATE [dbo].[CamapignScheduleTxnForService]
						SET [IsProcessed] = 1
						WHERE CamapignScheduleTxnForServiceID = @CamapignScheduleTxnForServiceID AND CampaignID = @CampaignID
					 END;
                 END;
             --COMMIT TRANSACTION;
             SELECT 1;
         END TRY
         BEGIN CATCH
             --IF @@ERROR <> 0
             --    ROLLBACK TRANSACTION;
             EXEC dbo.Usperrorhandling;
             SELECT 0;
         END CATCH;
     END;

GO

