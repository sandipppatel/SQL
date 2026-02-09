CREATE PROCEDURE [Beta_usp_IsExist_Candidate_ByEmail] 
/*
Author		:	Sweta Rana
Created ON.	:	6-11-2020
Description :	check whether candidate exist for same email  than provided candidateid
Parameter	:	
*/
 @Email VARCHAR(255)=NULL,
 @CandidateID int=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
		--Declare @ID int=0
	
		Select top 1 CandidateID from CandidateMaster cand With (Nolock) where 		
		(Email =CASE WHEN @Email<>'' AND @Email IS NOT NULL THEN @Email END					
		)
		and
		CandidateID<>@CandidateID

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

