

-- =============================================
-- Author        : Toseef Khilji
-- Create date   : 23 Oct 2023
-- Description   : Check Email Existence and Generate Random Number, Send Mail
-- EXEC usp_SC_App_Jobseeker_SentRegistrationEmail 'nojs1new@app.com'
-- =============================================
CREATE PROCEDURE [usp_SC_App_Jobseeker_SentRegistrationEmail]
    -- DECLARE
    @Email VARCHAR(255) = NULL
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
        EXEC TalentArbor.dbo.usp_SC_App_Jobseeker_SentRegistrationEmail @Email
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
        SELECT *
        FROM dbo.UDF_GetSPStatusAndMessage(0, 15);
    END;
        EXEC dbo.uspErrorHandling; -- Consider replacing this with a custom error handling procedure
    END CATCH;
END;

GO

