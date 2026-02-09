    
  
CREATE PROCEDURE[dbo].[Usp_SC_CheckCandidateJobFitStatus]          
-- =============================================          
-- Author:  vishakha thorave       
-- Create date: 30 May 2025          
-- Description: Check if candidates job fit analyasis is done if not return the candidate ids     
-- EXEC [Usp_SC_CheckCandidateJobFitStatus]  '67890;67891;67892',12345  
      
-- =============================================          
@CandidateIDs VARCHAR(500)=null,          
@RequirementID INT = 1                
AS          
BEGIN          
 BEGIN TRY          
  SET NOCOUNT ON;          
  BEGIN          
    
     DECLARE @CandidateList TABLE (CandidateID INT);  
  
        INSERT INTO @CandidateList (CandidateID)  
        SELECT TRIM(value)  
        FROM STRING_SPLIT(@CandidateIDs, ';')  
        WHERE TRIM(value) <> '';  
  
        DELETE CL  
        FROM @CandidateList CL  
        INNER JOIN AIDataLake.dbo.JobFitAnalysis JFA  
            ON JFA.CandidateID = CL.CandidateID  
           AND JFA.RequirementID = @RequirementID;  
  
		SELECT
		CL.CandidateID,
		ISNULL(CM.FirstName, '') + ' ' + ISNULL(CM.LastName, '') AS CandidateName
		FROM @CandidateList CL
		INNER JOIN CandidateMaster CM ON CM.CandidateID = CL.CandidateID;
  
  END                   
  SET NOCOUNT OFF;          
 END TRY          
 BEGIN CATCH          
 EXEC uspErrorHandling;          
 END CATCH;          
END

GO

