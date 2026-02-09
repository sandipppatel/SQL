
-- =============================================
-- Author        : Toseef Khilji
-- Create date   : 08 Dec 2023
-- Description   : send Forgot password Email
-- EXEC usp_SC_App_Jobseeker_SentForgotPasswordEmail 'nojs1@app.com' -> SP
-- EXEC usp_SC_App_Jobseeker_SentForgotPasswordEmail 'tijs1@app.com' --> SA
-- =============================================
CREATE PROCEDURE [usp_SC_App_Jobseeker_SentForgotPasswordEmail]
-- DECLARE
@Email VARCHAR(255) = NULL
AS
BEGIN
    BEGIN TRY
    EXEC TalentArbor.dbo.usp_SC_App_Jobseeker_SentForgotPasswordEmail @Email;
    END TRY
        BEGIN CATCH
            SELECT *
            FROM dbo.UDF_GetSPStatusAndMessage(0, 15);
            EXEC dbo.uspErrorHandling;
        END CATCH;
END;

GO

