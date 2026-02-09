

CREATE PROCEDURE [dbo].[Usp_Career_SendMailForResumeUpload]
-- =============================================
-- Author		: SHAILESH DESAI
-- Create date	: 05-FEB-2019
-- Description	: Email send to candidate for uploading the desktop resume.
-- Parameters	: Exec [Usp_Career_SendMailForResumeUpload]  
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
		   DECLARE @CreatedBy INT =  55;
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
						  @ResumeUrl VARCHAR(255) = CONCAT(@ResumeUploadURL,DBO.udf_EncryDecry(LTRIM(STR(@CandidateID)),1));
					 

				 SELECT @CandidateName = ISNULL([CandidateName],'') , @EmailTo = ISNULL(Email,'')
						  FROM [dbo].[vw_CandidateBasicDetail] WITH (NOLOCK)
							 WHERE CandidateID = @CandidateID
                   
			      SET @EmailTo = @Email;

                     SELECT @EmailBody = TemplateFile
                     FROM TemplateMaster
                     WHERE TemplateID = @EmailTemplateID;
                     SET @EmailBody = REPLACE(REPLACE(@EmailBody, '#resumeurl#', @ResumeUrl), '#JobseekerName#',@CandidateName);

					 Declare @ATTACH AS Beta_AttachmentType;
					 DECLARE @EmailSubjects VARCHAR(1000)= NULL;
					 SET @EmailSubjects = (SELECT TOP 1 TemplateTitle from TemplateMaster Where TemplateID = @EmailTemplateID)
				
					 EXEC [dbo].[Beta_usp_IU_EmailToCandidate]
					  @FromEmailID = 1,
					  @EmailTo = @EmailTo,
					  @EmailSubject = @EmailSubjects,
					  @EmailBody = @EmailBody,
					  @EmailSentTypeID = 1,
					  @CandidateID = @CandidateID,
					  @RequirementID = NULL,
					  @UserID = @CreatedBy,
					  @EmailReceiveFromSvcID = NULL,
					  @EmailStatusID = NULL,
					  @IsInstantMail = 0,
					  @CompanyID = 1,
					  @ATTACH = @ATTACH;				 
                     
                 END			  

         END TRY
         BEGIN CATCH             
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

