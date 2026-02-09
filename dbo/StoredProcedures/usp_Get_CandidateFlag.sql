CREATE PROCEDURE [usp_Get_CandidateFlag] 
/*
Author		:	Nikita
Created ON.	:	11/01/2016	
Description :	Flag for individual candidate
Parameter	:	
	exec [usp_Get_CandidateFlag] @CandidateID=97
    exec [usp_Get_CandidateFlag] @CandidateFlagID=706775
*/
 @CandidateID INT = 0
 ,@CandidateFlagID int=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	IF(@CandidateID<>0)
	BEGIN
		select  cf.CandidateFlagID
				,cf.CandidateID
				,cf.FlagID
				,cf.Comment			
		from CandidateFlag cf with (nolock)
		where cf.CandidateID=@CandidateID	
	END
	IF(@CandidateFlagID<>0)
	BEGIN
	 select   cf.CandidateFlagID
				,cf.CandidateID
				,cf.FlagID
				,cf.Comment			
		from CandidateFlag cf with (nolock)
		where cf.CandidateFlagID=@CandidateFlagID	
	END						


		
		
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

