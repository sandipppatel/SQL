
    
CREATE PROCEDURE  [Usp_SC_Get_RequirementSurveyTxn]    
 /*    
Author  : Haresh Kyada    
Created ON. : 10/21/2024    
*/    
@RequirementID INT = NULL    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON    
    
  SELECT RequirementSurveyTxnID
	,RequirementID
	,RST.SurveyResponseId
	FROM RequirementSurveyTxn RST WITH(NOLOCK)  
	INNER JOIN SurveyResponse SR WITH(NOLOCK)
		ON SR.SurveyResponseId=RST.SurveyResponseId
	
   WHERE RequirementID=@RequirementID   
  
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

