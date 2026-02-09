
CREATE PROCEDURE [Beta_usp_Career_Notification_AuthenticationCode]
-- =============================================
-- Author:Haresh Kyada
-- Create date:	15/12/2020
-- =============================================
-- Add the parameters for the stored procedure here
@CandidateID       Int=0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         -- Insert statements for procedure here
         BEGIN TRY
       
             DECLARE @EmailToCandidateID INT= 0,@RandEmailCode varchar(50)= NULL, @EmailBody VARCHAR(MAX)= '', @CandidateName VARCHAR(100)= '',@Minutes VARCHAR(20)
			 ,@Subject VARChar(200),@EmailTo VARCHAR(255)

             IF EXISTS
             (
                 SELECT 1
                 FROM CandidateMaster WITH (NOLOCK)
                 WHERE CandidateID = @CandidateID
             )
                 BEGIN
					
						SELECT @EmailBody=ViewContent,@Subject=ViewName FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/TwoFactorVerificationCodeCareer.cshtml'
						AND CompanyID=1

						SELECT @Minutes=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='TwoFactor.VerificationCode.ExpiredMinute'
						AND CompanyID=1

						
						
                     SELECT  @CandidateName = ISNULL([CandidateName], '')
						 ,@RandEmailCode=Code
						 ,@EmailTo=Email
                     FROM [dbo].[Beta_vw_Candidate_All_Detail] CD WITH(NOLOCK)
					 INNER JOIN CandidateTwoFactorAuthentication CTA WITH(NOLOCK)
						ON CTA.CandidateID=CD.CandidateID					 
                     WHERE CD.CandidateID = @CandidateID
                     
					 BEGIN TRAN;
                     

					  
                     SET @EmailBody = REPLACE(@EmailBody, '#UserName#', @CandidateName);
					 SET @EmailBody = REPLACE(@EmailBody, '#expiredminute#', @Minutes);
					 SET @EmailBody = REPLACE(@EmailBody, '#code#', @RandEmailCode);
					 SET @Subject = REPLACE(@Subject, '#code#', @RandEmailCode);

                     INSERT INTO [dbo].[EmailToCandidate]
                     ([FromEmailID],
                      [EmailTo],
                      [EmailSubject],
                      [EmailBody],
                      [EmailSentDate],
                      [EmailSentTypeID],
                      [RequirementID],
                      [UserID],
                      [CompanyID]
                     )
                     VALUES
                     (1,
                      @EmailTo,
					  @Subject,
                      @EmailBody,
                      GETDATE(),
                      1,
                      NULL,
                      55,
                      1
                     );
                     SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');
                     IF @EmailToCandidateID > 0
                        AND EXISTS
                     (
                         SELECT 1
                         FROM CandidateMaster WITH (NOLOCK)
                         WHERE Email = @EmailTo
                     )
                         BEGIN
                             INSERT INTO [dbo].[EmailToCandidateTxn]
                             (EmailToCandidateID,
                              CandidateID
                             )
                             VALUES
                             (@EmailToCandidateID,
                              @CandidateID
                             );
                             EXEC Beta_usp_IU_Replica_EmailToCandidate
                                  @EmailToCandidateID;
                         END;
                     COMMIT TRAN;
                     SELECT 1 AS 'Result';
                 END;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 ROLLBACK TRAN;
             EXEC uspErrorHandling;
             SELECT 0 AS 'Result';
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

