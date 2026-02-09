
CREATE PROCEDURE [Beta_usp_Report_UserSurveySummaryForGraphV3]
-- =============================================
-- Author		: Ravisha Joshi
-- Create date	: 22 Jan 2024
-- Description	: Get summary of User completed survey for Graph V2. 
-- Parameters	: Exec [Beta_usp_Report_UserSurveySummaryForGraphV3]  1,20
-- =============================================

@PageNo   INT = NULL,
@PageSize INT = NULL,
@StartDate DATETIME = NULL --N'2017-05-15'
,@EndDate DATETIME = NULL  --N'2017-05-31'
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

             DECLARE @SurveyMaster INT =  (SELECT KeyValue FROM AppConfig WHERE KeyText = 'Survey.UserSurvey' AND CompanyID = 1);

             WITH T
                  AS (SELECT DISTINCT
                             UM.UserID,
                             UM.DisplayUserName,
                             SQM.SurveyQuestionMasterId,
                             SQM.QuestionText AS QuestionText,
                             ISNULL(SAM.AnswerText,'10') AS AnswerText, --- SAM.AnswerText,
                             sam.CreatedBy,
                             sr.StartDateUtc AS SurveyDate
                      FROM dbo.SurveyResponse AS SR WITH (NOLOCK)
                      INNER JOIN dbo.SurveyResponseTxn AS SRT WITH (NOLOCK) ON sr.SurveyResponseId = srt.SurveyResponseId
                      LEFT JOIN dbo.UserMaster AS um WITH (NOLOCK) ON SR.MemberId = UM.UserID
                      INNER JOIN dbo.SurveyQuestionMaster AS SQM WITH (NOLOCK) ON SQM.SurveyQuestionMasterId = SRT.SurveyQuestionMasterId
                      LEFT JOIN dbo.SurveyAnswerMaster AS SAM WITH (NOLOCK) ON SRT.SurveyAnswerMasterId = SAM.SurveyAnswerMasterId
                                                                                          AND SQM.SurveyQuestionMasterId = SAM.SurveyQuestionMasterId
                       WHERE CAST(SR.StartDateUtc AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
					   AND sr.SurveyMasterID = @SurveyMaster
					 --  WHERE CRW.ReviewPeriodID IN(
      --                    SELECT TOP 1 ReviewPeriodID
      --                    FROM SurveyReviewPeriod WITH (NOLOCK)
					 --WHERE CAST(StartDate AS DATE) < CAST(GETDATE() AS DATE)
					 --ORDER BY StartDate DESC)
					 )
                  SELECT QuestionText,
                         ROUND(AVG(CAST(AnswerText AS decimal(5,2))), 2) AS ANSCOUNT,
                         COUNT(0) OVER() AS TotalCount,
						 Count(DISTINCT UserID) AS TotalUser
                  FROM T
                  GROUP BY QuestionText
                  ORDER BY QuestionText;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

