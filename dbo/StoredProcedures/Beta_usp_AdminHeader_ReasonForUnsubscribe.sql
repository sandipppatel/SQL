
CREATE PROCEDURE [Beta_usp_AdminHeader_ReasonForUnsubscribe]
/*
Author		: Haresh
Created On	: 02/20/2020
Description	: AdminHeader CallStatus details...............
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@SurveyOfferedAnswerID int=0
	,@CompanyID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		IF @PageSize IS NULL
		BEGIN
			SET @PageSize = 10
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @PageSize

		IF @StartDate IS NULL
			BEGIN
				SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
			END

		IF @EndDate IS NULL
			BEGIN
				SET @EndDate = GETDATE()
			END;
		ELSE
			BEGIN
				SET @EndDate = DATEADD(DD, 1, @EndDate);
			END;
		
		
		;with tmp as(
		 SELECT --COUNT(distinct cc.CandidateID) OVER () TotalCount, 
		 row_number() over(partition by  cc.candidateID order by cc.candidateID desc) ronum 
			,ISNULL(NULLIF(CONCAT (cm.FirstName,' ',NULLIF(CONCAT (cm.LastName,' '), ' ')), ''), cm.EMAIL) AS CandidateName
			,cm.CandidateID
			,ss.OfferedAnswerText
			,RepliedDate=(convert(varchar(12),cc.RepliedDate,101))
		FROM  CandidateRepliedWith cc WITH(NOLOCK)
		INNER JOIN CandidateMaster CM WITH(NOLOCK)
			ON CM.CandidateID=cc.CandidateID
		INNER JOIN SurveyOfferedAnswer ss WITH(NOLOCK) 
			ON ss.SurveyOfferedAnswerID=cc.SurveyOfferedAnswerID
		INNER JOIN SurveyQuestion s WITH(NOLOCK) 
			ON s.SurveyQuestionID=ss.SurveyQuestionID
		WHERE s.SurveyQuestionID=15 -- on live	
		AND ss.SurveyOfferedAnswerID=@SurveyOfferedAnswerID	
		AND RepliedDate BETWEEN  @StartDate AND @EndDate
		AND CC.CompanyID=@CompanyID
		)
		
		SELECT COUNT(CandidateID) OVER () TotalCount
		,* FROM TMP WHERE ronum=1
		ORDER BY CandidateID DESC
		--Offset @firstRecord rows
		--FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);


		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

