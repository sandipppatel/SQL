
CREATE PROCEDURE [Usp_Service_Update_Map_Candidate_Test_Result]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 18-04-2018
	-- Description	: Update the result is extract by service
	-- Parameters	: Exec [Usp_Service_Update_Map_Candidate_Test_Result] 1
	-- =============================================
	@EmailReceiveFromSvcCandidateID INT = 0
	,@CandidateID INT
	,@TestName VARCHAR(500)=NULL
	,@TestDate DATETIME=NULL
	,@ElapsedTime VARCHAR(20)=NULL
	,@QuestionsCorrect VARCHAR(50)=NULL
	,@PercentCorrect VARCHAR(10)=NULL
	,@PercentileRanking VARCHAR(10)=NULL
	,@GlobalAverage VARCHAR(10)=NULL
AS
BEGIN
	BEGIN TRY
			UPDATE EmailReceiveFromSvcCandidate SET IsTestResultEmail=1 
				WHERE EmailReceiveFromSvcCandidateID=@EmailReceiveFromSvcCandidateID

			Declare @EmailBody Varchar(max) = Null 
			 Select @EmailBody = ERSM.EmailBody from EmailReceiveFromSvcMaster ERSM WITH(NOLOCK) INNER JOIN 
				EmailReceiveFromSvcCandidate ERSC WITH(NOLOCK) ON ERSM.EmailReceiveFromSvcID = ERSC.EmailReceiveFromSvcID
				Where ERSC.EmailReceiveFromSvcCandidateID = @EmailReceiveFromSvcCandidateID


			IF(@CandidateID>0)
				BEGIN
					INSERT INTO CandidateTestResult(CandidateID
						 ,TestResult
						,TestName
						,TestDate
						,ElapsedTime
						,QuestionsCorrect
						,PercentCorrect
						,PercentileRanking
						,GlobalAverage)
					VALUES(@CandidateID
						,@EmailBody
						,@TestName
						,@TestDate
						,@ElapsedTime
						,@QuestionsCorrect
						,@PercentCorrect
						,@PercentileRanking
						,@GlobalAverage)
				END
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

