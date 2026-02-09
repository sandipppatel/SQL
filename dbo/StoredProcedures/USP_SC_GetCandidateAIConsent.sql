CREATE PROCEDURE   [dbo].[USP_SC_GetCandidateAIConsent]      
@CandidateId INT    -- Input parameter: Candidate's ID      
AS      
BEGIN      
    SET NOCOUNT ON;  -- Prevents extra result sets from interfering with SELECT statements      
	    BEGIN TRY      
        IF EXISTS (  SELECT 1    FROM CandidateAIConsent    WHERE CandidateId = @CandidateId  )      
        BEGIN      
            SELECT   CandidateId,    ConsentDate AS ConsentDate  FROM CandidateAIConsent     WHERE CandidateId = @CandidateId;      
       END      
        ELSE      
       BEGIN      
            SELECT    CAST(NULL AS INT) AS CandidateId,  CAST(NULL AS DATETIME) AS ConsentDate;      
       END      
    END TRY      
    BEGIN CATCH      
        SELECT ERROR_MESSAGE() AS ErrorMessage;      
    END CATCH      
END;

GO

