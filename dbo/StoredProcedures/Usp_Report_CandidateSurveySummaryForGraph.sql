

CREATE PROCEDURE [Usp_Report_CandidateSurveySummaryForGraph]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 28-03-2017
	-- Description	: Get summary of candidate completed survey for Graph. 
	-- Parameters	: Exec [usp_Report_CandidateSurveySummaryForGraph]  1,20
	-- Updated On	: 08/08/2017 -- issue fixed for the value of y-axis got increased - Shailesh D.
	-- =============================================
	@USERID INT = 0
	,@StartDate Datetime = NULL -- '2017-03-01', 
	,@EndDate Datetime = NULL -- '2017-03-29'
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
    
	IF (@StartDate IS NULL OR @StartDate= '')
		BEGIN
			SET @StartDate = CAST('1753-1-1' AS DATETIME)
		END

	IF (@EndDate IS NULL OR @EndDate = '')
		BEGIN
			SET @EndDate = GETDATE()
		END

	   ; WITH T AS
	   (
		  SELECT    DISTINCT UM.UserID, 
							 UM.DisplayUserName, 
							 SQ.QuestionText AS QuestionText, 
							 CASE WHEN SOA.OfferedAnswerText LIKE '%No%'  THEN 'No' ELSE 'Yes' END AS SurveyAnswer,
							 --CRW.SurveyOfferedAnswerID
							 SOA.OfferedAnswerText,
							 SOA.CreatedBy,
							 AM.ActionID,
							 AM.ActionName AS SurveyAction,
							 CRW.RepliedDate AS SurveyDate
		  FROM            dbo.CandidateRepliedWith AS  CRW WITH(NOLOCK) INNER JOIN
							  dbo.UserMaster AS um WITH(NOLOCK) ON CRW.UserID = UM.UserID INNER JOIN
							  dbo.SurveyQuestion AS SQ WITH(NOLOCK)ON CRW.SurveyQuestionID = SQ.SurveyQuestionID INNER JOIN
							  dbo.SurveyOfferedAnswer AS SOA WITH(NOLOCK) ON CRW.SurveyOfferedAnswerID = SOA.SurveyOfferedAnswerID AND 
							  SQ.SurveyQuestionID = SOA.SurveyQuestionID
							  INNER JOIN [dbo].[SurveyQuestionAction] AS SQA WITH(NOLOCK) ON SQA.SurveyQuestionID = SQ.SurveyQuestionID
							  INNER JOIN DBO.ActionMaster AS AM WITH(NOLOCK) ON AM.ActionID = SQA.ActionID 
							  INNER JOIN Selection AS S WITH(NOLOCK) ON S.CandidateID = CRW.CandidateID
					  WHERE  (((@USERID IS NULL OR @USERID = 0) AND 1 = 1)
							 OR 
							((@USERID IS NOT NULL AND @USERID > 0) AND CRW.UserID = @USERID))
							AND CAST(CRW.RepliedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
		 )
	   SELECT QuestionText, SurveyAnswer,SurveyAction, Cast(COUNT(1) as decimal(8,2)) ANSCOUNT ,Count(0) Over() AS TotalCount
			 FROM T 
				GROUP BY QuestionText, SurveyAnswer, SurveyAction, ActionID 
			ORDER BY ActionID, QuestionText, SurveyAnswer 

	   END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END;

GO

