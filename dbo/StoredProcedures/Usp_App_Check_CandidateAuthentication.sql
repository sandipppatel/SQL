-- =============================================
-- Author: Sudhir Chovatia
-- Create date: 11 Feb 2021
-- Description: To Get Candidate Authentication
-- parameters: Exec [dbo].[Usp_App_Check_CandidateAuthentication]
-- =============================================
CREATE PROCEDURE [Usp_App_Check_CandidateAuthentication]
-- Add the parameters for the stored procedure here
@AuthToken                 VARCHAR(1024) = NULL

AS
BEGIN
    BEGIN TRY		
				
		SELECT 
            1 AS Status,
            CA.CandidateAuthenticationID,
            CA.CandidateID,
            CA.AuthToken,
            CA.Email,
            CA.FirstName,
            CA.LastName,
            CA.IsActive
            FROM CandidateAuthentication CA WHERE CA.AuthToken = @AuthToken  
	END TRY
	
	BEGIN CATCH
		Rollback Transaction 
		EXEC dbo.uspErrorHandling;
        SELECT *FROM DBO.UDF_GetSPStatusAndMessage(0, 207);
	END CATCH
END

GO

