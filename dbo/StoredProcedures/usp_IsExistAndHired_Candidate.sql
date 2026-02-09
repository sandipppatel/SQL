
CREATE PROCEDURE [usp_IsExistAndHired_Candidate] 
/*
Author		:	Haresh Kyada
Created ON.	:	28/08/2018
Description :	check whether candidate exist and is hired
Parameter	:	
*/
 @Email VARCHAR(255)=NULL 
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON	
			
		select top 1 CandidateID From 
			vw_HiredCandidateList where candidateId 
			in ( select CandidateId from CandidateMaster with(nolock)
			 where Email=@Email)		
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

