
CREATE PROCEDURE [dbo].[Beta_usp_Get_CandidateDetailsForReferenceRequest]                                 
--===============================================                                
 --Author  : Ravisha Joshi                           
 --Created ON. : 30-Oct-2025                                
 --Description : Candidate Details for Reference Request
 --Parameter : exec [Beta_usp_Get_CandidateDetailsForReferenceRequest] 2790945                                 
--===============================================                                                                          
--DECLARE                                            
 @CandidateID INT = 0      
AS                                
                                
BEGIN                                
	BEGIN TRY                                
	SET NOCOUNT ON                           
         SELECT 
			CandidateID,
			CompanyID
		 FROM
			CandidateMaster WITH(NOLOCK)
		WHERE 
			CandidateID = @CandidateID                            
                                 
	END TRY                                
	BEGIN CATCH                                
		EXEC uspErrorHandling                                
	END CATCH;                                
END

GO

