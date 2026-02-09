
CREATE PROCEDURE [dbo].[Beta_Usp_Career_EmailToCandidateRegistration]
-- =============================================
-- Author:		Apeksha Patel
-- Create date:	26-March-2019
-- Description:	Send email on Candidate On Registration / On third step of reg.
--EXEC [dbo].[Beta_Usp_Career_EmailToCandidateRegistration]
-- =============================================
-- Add the parameters for the stored procedure here
@EmailTo                     VARCHAR(255) = NULL,
@SiteUrl					 VARCHAR(255) = NULL,
@CompanyID                    INT           = 0,
@AutoGenratedSourceProsUserId INT           = 0,
@MailBCC                      VARCHAR(1000) = NULL
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
             DECLARE @EmailTemplateID INT= 85;
           
             DECLARE @EmailToCandidateID INT= 0, @EmailBody NVARCHAR(MAX)= '',@CandidateID INT= 0,@FirstName VARCHAR(255)='',@LastName VARCHAR(MAX) = '',@DisplayDetailAddress VARCHAR(MAX) = '';
			

             IF( @EmailTo  IS NOT NULL
                AND @EmailTo  != ''
                AND @SiteUrl  IS NOT NULL
                AND @SiteUrl  != '')
				 IF EXISTS
             (
                 SELECT 1
                 FROM CandidateMaster WITH (NOLOCK)
                 WHERE Email = @EmailTo
             )
                 BEGIN
				  SELECT TOP 1 @CandidateID = CandidateID
								,@FirstName = FirstName
								,@LastName = LastName
								,@DisplayDetailAddress = FullAddress
                     FROM [dbo].[Beta_vw_Candidate_All_Detail] WITH (NOLOCK)
                     WHERE Email = @EmailTo;
                     BEGIN TRAN;
                     SELECT @EmailBody = TemplateFile
                     FROM TemplateMaster WITH (NOLOCK)
                     WHERE TemplateID = @EmailTemplateID;

						SET @EmailBody = REPLACE(@EmailBody, '#SiteUrl#', ISNULL(@SiteUrl,''));
					    SET @EmailBody = REPLACE(@EmailBody, '#Datetime#', GETDATE());

                        SET @EmailBody = REPLACE(@EmailBody, '#FirstName#', ISNULL(@FirstName,''));
					    SET @EmailBody = REPLACE(@EmailBody, '#LastName#', ISNULL(@LastName,''));

						 SET @EmailBody = REPLACE(@EmailBody, '#Email#', ISNULL(@EmailTo,''));
					    SET @EmailBody = REPLACE(@EmailBody, '#DisplayDetailAddress#', ISNULL(@DisplayDetailAddress,''));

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
                      @MailBCC,
                     (
                         SELECT TemplateTitle
                         FROM TemplateMaster WITH (NOLOCK)
                         WHERE TemplateID = @EmailTemplateID
                     ),
                      @EmailBody,
                      GETDATE(),
                      1,
                      NULL,
                      @AutoGenratedSourceProsUserId,
                      @CompanyID
                     );
                     SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');
                     IF(@EmailToCandidateID > 0)
                         BEGIN
                         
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

