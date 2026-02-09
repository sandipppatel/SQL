

CREATE PROCEDURE [Beta_usp_Delete_Candidate_Reference] 
--==================================================
	--Author		:	Haresh Kyada
	--Created ON.	:	28/11/2017
	--Description	:	Delete references for individual candidate
	--Parameter		:	exec [usp_Delete_Candidate_Reference] @CandidateID=97	
--==================================================
 @CandidateRefID int=0
AS
BEGIN
	BEGIN TRY
		DELETE [dbo].[CandidateReference]  WHERE CandidateRefID=@CandidateRefID			
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

