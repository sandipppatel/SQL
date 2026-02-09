
CREATE PROCEDURE [dbo].[Usp_RTN_SendMailForRegistrationVerification]
-- =============================================
-- Author		: SANDIP PATEL
-- Create date	: 21-11-2018
-- Description	: Email send to candidate for verification process before his registration.
-- Parameters	: Exec [Usp_RTN_SendMailForRegistrationVerification]  'sandippatel@rangam.com' 
-- =============================================
-- Add the parameters for the stored procedure here		
@EmailTo   VARCHAR(250) = NULL,
@Name VARCHAR(250) = NULL 
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from

             SET NOCOUNT ON;

             IF @EmailTo IS NULL
                OR @EmailTo = ''
                 BEGIN
                     SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage(0, 107);  --SELECT 107 AS MessageID;
                     RETURN;
                 END;

             DECLARE @EmailTemplateID INT= 70; ----  Email TemplateMaster Data ID for Email Verification.

             DECLARE @CreatedBy INT=
             (
                 SELECT TOP 1 UserID
                 FROM UserMaster
                 WHERE DisplayUserName = 'RTN'
             );

             DECLARE @EmailToCandidateID INT= 0, 
		   @CandidateID INT= NULL, 
		   @RandEmailCode INT= 0, 
		   @EmailBody VARCHAR(MAX)= '';

             ReGenerateCode:
             SET @RandEmailCode = CAST((RAND() * (899999) + 100000) AS INT); --CAST(RAND()*1000000 as INT)

             IF LEN(@RandEmailCode) = 3
                 BEGIN
                     SET @RandEmailCode = '750'+@RandEmailCode;
                 END;
             ELSE
             IF LEN(@RandEmailCode) = 4
                 BEGIN
                     SET @RandEmailCode = '90'+@RandEmailCode;
                 END;
             ELSE
             IF LEN(@RandEmailCode) = 5
                 BEGIN
                     SET @RandEmailCode = '0'+@RandEmailCode;
                 END;
             ELSE
             IF LEN(@RandEmailCode) < 3
                 BEGIN
                     GOTO ReGenerateCode;
                 END;;;


             BEGIN TRAN;
            
		   SELECT @EmailBody = TemplateFile
             FROM TemplateMaster
             WHERE TemplateID = @EmailTemplateID;

             SET @EmailBody = REPLACE(REPLACE(@EmailBody, '#EmailCode#', RTRIM(LTRIM(STR(@RandEmailCode)))),'#Candidate#', ISNULL(@Name, ''));
             
		   IF EXISTS (Select 1 from CandidateAppVerification Where VerificationEmail =@EmailTo and VerificationType = 2)
			 BEGIN
				DELETE  FROM CandidateAppVerification Where VerificationEmail =@EmailTo and VerificationType = 2
			 END

		   INSERT INTO dbo.CandidateAppVerification
					(EmailCode,
					 CandidateId,
					 IsVerify,
					 VerificationType,
					 VerificationEmail
					)
             VALUES
					(@RandEmailCode,
					 @CandidateID,
					 0,
					 2, ---------  1 -> Reset Password Verification and 2 -> Registration Verification  
					 @EmailTo
					);
             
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
					(1,
					 @EmailTo,
					(
					    SELECT TOP 1 TemplateTitle
					    FROM TemplateMaster
					    WHERE TemplateID = @EmailTemplateID
					),
					 @EmailBody,
					 GETDATE(),
					 6, ----- Confirmation in EmailSentTypeMaster Table
					 NULL,
					 @CreatedBy
					);

             SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');
             
		   IF @EmailToCandidateID > 0
                 BEGIN
                     EXEC usp_IU_Replica_EmailToCandidate
                          @EmailToCandidateID;
                 END;
             COMMIT TRAN;
             IF @@TRANCOUNT = 0
                 BEGIN
                     SELECT *,
                            @EmailTo AS Email, @RandEmailCode AS RandEmailCode
                     FROM dbo.UDF_GetSPStatusAndMessage(1, 223);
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

