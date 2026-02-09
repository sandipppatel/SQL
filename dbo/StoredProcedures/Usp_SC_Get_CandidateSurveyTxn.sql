CREATE PROCEDURE  [Usp_SC_Get_CandidateSurveyTxn]        
 /*------------------------------------------------        
Author  : Vishakha Thorave      
Created ON. : 05/11/2024        
*/-----------------------------------------------------        
@CandidateID INT = NULL        
AS        
BEGIN        
	BEGIN TRY        
		SET NOCOUNT ON    
		
			SELECT top 1 
				CST.CandidateSurveyTxnID    
				,CST.CandidateID  
				,CST.SurveyResponseId    
			FROM CandidateSurveyTxn CST WITH(NOLOCK)      
			INNER JOIN SurveyResponse SR WITH(NOLOCK)    
				ON SR.SurveyResponseId=CST.SurveyResponseId    
			WHERE CandidateID=@CandidateID   
			order by 1 desc --it will fect the last entry of response      
	END TRY               
	BEGIN CATCH        
		EXEC uspErrorHandling        
	END CATCH;        
END

GO

