

CREATE PROCEDURE [dbo].[Beta_Usp_Career_SendForgotPasswordEmail]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	18th March 2019
-- Description:	Send email on ForgotPassword for career site
-- =============================================
-- Add the parameters for the stored procedure here
/*        
----------------------------------------------------------------------------------------------------        
Update History :-        
----------------------------------------------------------------------------------------------------        
SrNo.     UpdatedDate     UpdatedBy           Description        
1.        03 April 2025    Srishti Gaur        Replace Carrer URL to TA   
*/    
@EmailTo       VARCHAR(255) = NULL,
@CreatePassUrl VARCHAR(2000) = NULL
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         -- Insert statements for procedure here
         BEGIN TRY
             DECLARE @EmailTemplateID INT= 77, @WebUrl VarchaR(250) = null;
		   
		 SELECT TOP 1 @WebUrl = KeyValue
			 FROM AppConfig  WITH (NOLOCK)
			 WHERE CompanyID = 1
				  AND KeyText = 'TalentArbor.SiteUrl';

		 IF EXISTS(Select 1 from  CandidateMaster CM WITH(NOLOCK) INNER JOIN Candidateflag CF WITH(NOLOCK) ON CM.Candidateid = CF.Candidateid
							 Where CF.Flagid  in (4,2,11,14) and cm.Email  = @EmailTo)
 				BEGIN
					SELECT 0 AS 'Result';
					Return;
				END

             DECLARE @EmailToCandidateID INT= 0, @CandidateID INT= 0, @RandEmailCode INT= 0, @EmailBody NVARCHAR(MAX)= '', @CandidateName VARCHAR(100)= '';
             IF EXISTS
             (
                 SELECT 1
                 FROM CandidateMaster WITH (NOLOCK)
                 WHERE Email = @EmailTo
             )
                 BEGIN
                     SELECT TOP 1 @CandidateID = CandidateID,
                                  @CandidateName = ISNULL([CandidateName], '')
                     FROM [dbo].[Beta_vw_Candidate_All_Detail] WITH (NOLOCK)
                     WHERE Email = @EmailTo;
                     BEGIN TRAN;
                     SELECT @EmailBody = TemplateFile
                     FROM TemplateMaster WITH (NOLOCK)
                     WHERE TemplateID = @EmailTemplateID;
                     SET @EmailBody = REPLACE(REPLACE(@EmailBody, '#UserName#', @CandidateName), '#SourceProsCandidateURL#', CONCAT(@WebUrl,@CreatePassUrl));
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
                     (
                         SELECT TOP 1 TemplateTitle
                         FROM TemplateMaster WITH (NOLOCK)
                         WHERE TemplateID = @EmailTemplateID
                     ),
                      @EmailBody,
                      GETDATE(),
                      14,
                      NULL,
                      1,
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

