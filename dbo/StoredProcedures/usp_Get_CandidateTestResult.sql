CREATE PROCEDURE [usp_Get_CandidateTestResult] 
/*
Author		:	Nikita
Created ON.	:	08/10/2015
Description :	Test Result for individual candidate
Parameter	:	exec [usp_Get_CandidateTestResult]  7
   
*/
 @CandidateID INT = 0
 ,@CandidateTestID int=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	IF(@CandidateID<>0)
	BEGIN
		select  ctr.CandidateTestID
				,CTR.TestResult
				,CTR.Rating
				,CTR.Comment
				,CTR.CandidateID
			from CandidateTestResult ctr with (nolock)
		where ctr.CandidateID=@CandidateID 
	END				
	IF(@CandidateTestID<>0)
	BEGIN
		 Select CandidateTestID
			 ,TestResult
			 ,Rating
			 ,Comment
			 ,CandidateID
		from CandidateTestResult 
			WHERE CandidateTestID=@CandidateTestID
	END	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

