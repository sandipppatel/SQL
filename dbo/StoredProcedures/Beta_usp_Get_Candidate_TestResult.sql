


CREATE PROCEDURE [Beta_usp_Get_Candidate_TestResult] 
--==================================================
	--Author		:	Haresh Kyada
	--Created ON.	:	28/11/2017
	--Description	:	Test Result for individual candidate
	--Parameter		:	exec [usp_Get_Candidate_TestResult]  7   
--==================================================
 @CandidateTestID int=0
AS

BEGIN
	BEGIN TRY
		SELECT CandidateTestID
			,TestResult
			,Rating
			,Comment
			,CandidateID
		FROM CandidateTestResult 
		WHERE CandidateTestID=@CandidateTestID	
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

