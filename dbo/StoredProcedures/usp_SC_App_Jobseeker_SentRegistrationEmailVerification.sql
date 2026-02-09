

-- =============================================
-- Author: Toseef Khilji
-- Create date: 23 Oct 2023
-- Description: Check Email Existence and Generate Random Number, Send Mail
-- EXEC usp_SC_App_Jobseeker_SentRegistrationEmailVerification 'sajs1@sql.com',	657897
-- =============================================
CREATE PROCEDURE [usp_SC_App_Jobseeker_SentRegistrationEmailVerification]
    @Email VARCHAR(255) = NULL,
    @EmailCode INT = 0,
    @VerificationType INT = 2
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

        EXEC TalentArbor.dbo.usp_SC_App_Jobseeker_SentRegistrationEmailVerification
        @Email = @Email,
        @EmailCode = @EmailCode,
        @VerificationType = @VerificationType
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        EXEC dbo.uspErrorHandling;
        SELECT *
        FROM dbo.UDF_GetSPStatusAndMessage(0, 15);
    END CATCH;
END;

GO

