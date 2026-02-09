CREATE PROCEDURE [Beta_Usp_Email_Insert_PrivacyPolicyContactUs]
-- =============================================
-- Author:		Apeksha Patel
-- Create date:	11-June-2019
-- Description:	Send email on Privacy Policy contact Us
---				EXEC [Beta_Usp_Email_Insert_PrivacyPolicyContactUs]
-- =============================================
-- Add the parameters for the stored procedure here
@PrivacyPolicyContactUsID INT = 0,
@PrivacyPolicyQuestionMasterID INT = 0 ,
@Email						VARCHAR(255) = NULL,
@Description			VARCHAR(MAX) = NULL
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         -- Insert statements for procedure here
         BEGIN TRY
             DECLARE @EmailTemplateID INT= 94,@EmailTo VarchaR(255) = 'cio@rangam.com',@Question VARCHAR(500) = NULL;
		   
	   SELECT TOP 1 @Question = QustionDescription
			 FROM PrivacyPolicyQuestionMaster PPQM WITH(NOLOCK) 
			 WHERE PPQM.PrivacyPolicyQuestionMasterID=	@PrivacyPolicyQuestionMasterID

             DECLARE @EmailBody VARCHAR(MAX)= '';
             
                 BEGIN
                  
                     BEGIN TRAN;

                     SELECT @EmailBody = TemplateFile
                     FROM TemplateMaster WITH (NOLOCK)
                     WHERE TemplateID = @EmailTemplateID;
                     SET @EmailBody = REPLACE(REPLACE(REPLACE(@EmailBody, '#Email#', @Email), '#Question#', @Question),'#Request#', @Description);
                     INSERT INTO [dbo].[EmailNotificationToUser]
                     ([EmailTo],
                      [EmailBCC],
				  [EmailCC],
                      [EmailSubject],
                      [EmailBody],
                      [SentDate],
				  [FromEmailID],
                      [SenderUserID],
                      [IsMailSent],
                      [MailAttempt],
                      [CompanyID]
                     )
                     VALUES
                     (@EmailTo,
					 null,
					 null,
					 (
                         SELECT TOP 1 TemplateTitle
                         FROM TemplateMaster WITH (NOLOCK)
                         WHERE TemplateID = @EmailTemplateID
                     ),
					 @EmailBody,
					  GETDATE(),
					  null,
					  null,
					  0,
					  0,
					  1);
                  
                  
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

