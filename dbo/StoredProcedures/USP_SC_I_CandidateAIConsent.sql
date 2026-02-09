CREATE PROCEDURE   [dbo].[USP_SC_I_CandidateAIConsent]  
 @CandidateId INT  
AS  
BEGIN  
    SET NOCOUNT ON;  
    BEGIN TRY  
        INSERT INTO CandidateAIConsent (CandidateId, ConsentDate)  VALUES (@CandidateId, GETDATE());  
        SELECT 'Consent recorded successfully.' AS Result;  
    END TRY  
    BEGIN CATCH  
       IF ERROR_NUMBER() IN (2601, 2627)  
        BEGIN  
          SELECT 'Consent already exists for this candidate. Insert skipped.' AS Result;  
        END  
        ELSE  
        BEGIN  
            SELECT CONCAT('An error occurred: ', ERROR_MESSAGE()) AS Result;  
        END  
    END CATCH  
END;

GO

