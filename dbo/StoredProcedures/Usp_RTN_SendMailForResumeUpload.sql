
------------------------------------------------

CREATE PROCEDURE [dbo].[Usp_RTN_SendMailForResumeUpload]
-- =============================================
-- Author		: SANDIP PATEL
-- Create date	: 12-11-2018
-- Description	: Email send to candidate for uploading the desktop resume.
-- Parameters	: Exec [Usp_RTN_SendMailForResumeUpload]  
-- =============================================
-- Add the parameters for the stored procedure here		
@CandidateID INT= NULL,
@Email Varchar(250) = NULL
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from

             SET NOCOUNT ON;

		   DECLARE @ResumeUploadURL VARCHAR(200)= NULL;
             SELECT @ResumeUploadURL = URLName
             FROM WebsiteURL  WITH(NOLOCK)
             WHERE URLID = 5;

		   DECLARE @EmailTemplateID int  = 71
		   DECLARE @CreatedBy INT =  (SELECT TOP 1 UserID
								FROM USerMaster
								WHERE DisplayUserName = 'RTN')
             IF EXISTS
             (
                 SELECT 1
                 FROM CandidateMaster WITH (NOLOCK)
                 WHERE CandidateID = @CandidateID
             )
                 BEGIN
				
                     DECLARE @EmailToCandidateID INT= 0, 
						  @EmailBody VARCHAR(MAX)= '',
						  @EmailTo VARCHAR(255) = '',
						  @CandidateName VARCHAR(100) = '',
						  @ResumeUrl VARCHAR(255) = CONCAT(@ResumeUploadURL,DBO.AESEncrypt(LTRIM(STR(@CandidateID))));

				 SELECT @CandidateName = ISNULL([CandidateName],'') , @EmailTo = ISNULL(Email,'')
						  FROM [dbo].[vw_CandidateBasicDetail] WITH (NOLOCK)
							 WHERE CandidateID = @CandidateID
                   
			      SET @EmailTo = @Email;

                     BEGIN TRAN;

                     SELECT @EmailBody = TemplateFile
                     FROM TemplateMaster
                     WHERE TemplateID = @EmailTemplateID;
                     SET @EmailBody = REPLACE(REPLACE(@EmailBody, '#resumeurl#', @ResumeUrl), '#JobseekerName#',@CandidateName);

				 
                     INSERT INTO [dbo].[EmailToCandidate]
                     ([FromEmailID],
                      [EmailTo],
                      [EmailSubject],
                      [EmailBody],
                      [EmailSentDate],
                      [EmailSentTypeID],
                      [RequirementID],
                      [UserID]
                     )
                     VALUES
                     (
				 1,
                     @EmailTo,
                     (SELECT TOP 1 TemplateTitle from TemplateMaster Where TemplateID = @EmailTemplateID ) ,
                     @EmailBody,
                     GETDATE(),
                     1,
                     NULL,
                     @CreatedBy
                     );
                     SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');
                     IF @EmailToCandidateID > 0
                        AND EXISTS
                     (
                         SELECT 1
                         FROM CandidateMaster WITH (NOLOCK)
                         WHERE CandidateID = @CandidateID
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
                             EXEC usp_IU_Replica_EmailToCandidate
                                  @EmailToCandidateID;
                         END;
                     COMMIT TRAN;
                     IF @@TRANCOUNT = 0
                         BEGIN
                             SELECT *, @CandidateID AS CandidateID, @ResumeUrl as ResumeUrl
                             FROM dbo.UDF_GetSPStatusAndMessage(1, 32);
                         END;
                 END
			  ELSE 
			  BEGIN
				 SELECT *
				 FROM dbo.UDF_GetSPStatusAndMessage(0, 206);
			  END;

         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage(0, 15);
                 END;
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

