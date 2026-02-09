
CREATE PROCEDURE[Usp_SC_SendMailForVerification]
-- =============================================
-- Author		: SUNIL PATEL
-- Create date	: 06-12-2021
-- Description	: Email send to employee for verification process 
-- EXEC command	: Exec [Usp_SC_SendMailForVerification] 'test@rangam.com'
-- =============================================
-- Add the parameters for the stored procedure here		
@EmailTo   VARCHAR(250) 
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from

             SET NOCOUNT ON;            

            
             DECLARE  
			   @CandidateID INT= NULL, 
			   @RandEmailCode INT= 0; 
		   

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
		 
             
		   IF EXISTS (Select 1 from CandidateAppVerification Where VerificationEmail =@EmailTo and VerificationType = 2)
			 BEGIN
				DELETE  FROM CandidateAppVerification Where VerificationEmail =@EmailTo and VerificationType = 2
			 END

		   INSERT INTO dbo.CandidateAppVerification
					(EmailCode,
					 CandidateId,
					 IsVerify,
					 VerificationType,
					 VerificationEmail,
					 EntryDate
					)
             VALUES
					(@RandEmailCode,
					 @CandidateID,
					 0,
					 2, ---------  1 -> Reset Password Verification and 2 -> Registration Verification  
					 @EmailTo,
					 getDate()
					);
             
		 
             COMMIT TRAN;
             IF @@TRANCOUNT = 0
                 BEGIN
                     SELECT @RandEmailCode 
                 END;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     SELECT 0
                 END;
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

