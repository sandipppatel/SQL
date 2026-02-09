
CREATE PROCEDURE [Bata_Usp_Career_IU_CandidateResetForgotPassword]
-- =============================================
-- Author		: Vaibhavi Raval 
-- Create date	: 18 march 2019
-- Description	: Update Candidate master password
-- Parameters	: EXEC [Bata_Usp_Career_IU_CandidateResetForgotPassword]  1, 'adsd' 
-- Updated By	: Shailesh Desai On 14 march 2023 for Change password to password hash for security : feedback by Pfizer
-- =============================================	
@Email  VARCHAR(255)  = NULL,
@NewPwd NVARCHAR(100) = NULL,
@PasswordHashEncoded NVARCHAR(2048) = NULL,
@Salt	VARBINARY(32)	= NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@PasswordHashEncoded IS NULL
                OR @PasswordHashEncoded = N'')
                 BEGIN
                     SELECT 0 AS 'Result';
                     RETURN;
                 END;
             IF(@Email <> ''
                AND @Email IS NOT NULL )
                --AND @NewPwd IS NOT NULL)
                 BEGIN
                     --SET @NewPwd = DBO.udf_EncryDecry(@NewPwd, 1);
                     IF EXISTS
                     (
                         SELECT 1
                         FROM [dbo].[CandidateMaster]
                         WHERE Email = @Email
                     )
                         BEGIN
                             UPDATE [dbo].[CandidateMaster]
                               SET
                                   --PASSWORD = @NewPwd,
								   PasswordHashEncoded = @PasswordHashEncoded
									,Salt = @Salt
                             WHERE Email = @Email;
					    SELECT 1 AS 'Result';
                         END;
                 END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

