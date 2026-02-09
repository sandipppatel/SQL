


CREATE PROCEDURE [Beta_usp_GetAll_Candidate_TestResult] 
--====================================================
	--Author		:	Haresh Kyada
	--Created ON.	:	27/11/2017
	--Description	:	Test Result for individual candidate
	--Parameter		:	exec [usp_Get_CandidateTestResult]  7   
--====================================================
 @CompanyID TINYINT=0
 ,@CandidateID INT = 0 
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	SELECT ctr.CandidateTestID
		,CTR.TestResult
		,CTR.Rating
		,CTR.Comment
		,CTR.CandidateID
	FROM CandidateTestResult ctr WITH (NOLOCK)
	WHERE ctr.CandidateID=@CandidateID AND ctr.CompanyID=@CompanyID
	
	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

