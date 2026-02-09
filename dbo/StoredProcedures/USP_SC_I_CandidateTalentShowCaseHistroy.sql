CREATE PROCEDURE [dbo].[USP_SC_I_CandidateTalentShowCaseHistroy]     
/*--------------------------------------------------------------------------------   
Author  : Vishakha Thorave   
Created ON. : 07/02/2025    
Description : To Insert Candidate TalentShowCase Histroy  
Parameter : exec [USP_SC_I_CandidateTalentShowCaseHistroy]  @CandidateID = 0,  @FlagIDs = NULL    
----------------------------------------------------------------------------------*/      
@CandidateID INT = 0,   
@ReasonIds VARCHAR(200) = NULL,    
@Comment VARCHAR(MAX) = NULL,    
@CreatedBy INT = 0    
AS    
    
BEGIN    
  BEGIN TRY    
    SET NOCOUNT ON  
	DECLARE @CandidateTalentShowCaseHistoryID INT;
  IF(@CandidateID<>0)    
   BEGIN               
      INSERT INTO CandidateTalentShowCaseHistory    
      (         
		CandidateID,                  
		TalentShowCaseReasonIDS,  
		Comment,                        
		CreatedBy    
      )    
      VALUES(@CandidateID,@ReasonIds,@Comment,@CreatedBy) 
	   SET @CandidateTalentShowCaseHistoryID = SCOPE_IDENTITY();
   END    
    SELECT @CandidateTalentShowCaseHistoryID AS SUCCESS    
    
 SET NOCOUNT OFF    
  END TRY    
  BEGIN CATCH    
    EXEC uspErrorHandling    
 SELECT 0 AS SUCCESS    
  END CATCH;    
END

GO

