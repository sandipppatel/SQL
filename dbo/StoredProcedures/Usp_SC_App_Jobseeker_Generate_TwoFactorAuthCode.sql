
CREATE PROCEDURE [Usp_SC_App_Jobseeker_Generate_TwoFactorAuthCode]
-- =============================================
-- Author     :	Toseef Khilji
-- Create date: 28 Feb 2024
-- Description:	Generate Two Factor Authentication Code(Copy form SP)
-- Parameters : Exec [Usp_SC_App_Jobseeker_Generate_TwoFactorAuthCode] 13996
-- =============================================
@CandidateID AS INT = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @ID INT=0;		
	    DECLARE @RandomCode VARCHAR(10) = '';
        SET @RandomCode = CAST(CAST(RAND() * 900000 + 100000 AS INT) AS VARCHAR(10));

		IF(EXISTS (SELECT 1 FROM CandidateTwoFactorAuthentication WITH(NOLOCK) WHERE CandidateID= @CandidateID))
			BEGIN
				BEGIN TRANSACTION;
					UPDATE [dbo].[CandidateTwoFactorAuthentication]
					SET [Code] = @RandomCode
					,[DateGeneratedUtc] = GETUTCDATE()
					 WHERE CandidateID= @CandidateID
				COMMIT TRANSACTION;

                -- Email verification and sending logic
                    DECLARE @EmailTemplateID INT = 329;
                    DECLARE @EmailToCandidateID INT = 0 ;
                    DECLARE @EmailBody VARCHAR(MAX) = '', @EmailTitle VARCHAR(512) = '', @Email VARCHAR(512) = '', @Name VARCHAR(512) = '';

                    SELECT @Email = [Email], @Name = [FirstName] FROM CandidateMaster WITH(NOLOCK) WHERE CandidateID= @CandidateID
                    -- Fetch email template
                    SELECT @EmailBody = [EmailBody], @EmailTitle = [Subject]
                    FROM vw_SC_App_MergedEmailTemplate
                    WHERE TenantTemplateTxnId = @EmailTemplateID;

                    SET @EmailBody = REPLACE(@EmailBody, '#OTP#', @RandomCode);
                    SET @EmailBody = REPLACE(@EmailBody, '#Name#', RTRIM(LTRIM(@Name)));
                
                    EXEC usp_SC_App_SentEmail @Email, @EmailTitle,  @EmailBody;

		    SELECT @RandomCode AS TwoFactorCode,1 AS Status , 'Two-factor Authentication code has been successfully sent.' AS Message, @CandidateID as CandidateID;
                            
		END;

	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
			SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 237);
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

