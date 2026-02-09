

CREATE PROCEDURE [Beta_usp_Report_UserSurveySummaryForGraphV2]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 25-11-2022
-- Description	: Get summary of User completed survey for Graph V2. 
-- Parameters	: Exec [Beta_usp_Report_UserSurveySummaryForGraphV2]  1,20
-- =============================================

@PageNo   INT = NULL,
@PageSize INT = NULL,
@StartDate DATETIME = NULL --N'2017-05-15'
,@EndDate DATETIME = NULL  --N'2017-05-31'
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             WITH T
                  AS (SELECT DISTINCT
                             UM.UserID,
                             UM.DisplayUserName,
                             SQ.UserSurveyQuestionID,
                             SQ.UserQuestionText AS QuestionText,
                             SOA.UserOfferedAnswerText,
                             SOA.CreatedBy,
                             CRW.RepliedDate AS SurveyDate
                      FROM dbo.UserRepliedWith AS CRW WITH (NOLOCK)
                           INNER JOIN dbo.UserMaster AS um WITH (NOLOCK) ON CRW.UserID = UM.UserID
                           INNER JOIN dbo.UserSurveyQuestion AS SQ WITH (NOLOCK) ON CRW.UserSurveyQuestionID = SQ.UserSurveyQuestionID
                           LEFT JOIN dbo.UserSurveyOfferedAnswer AS SOA WITH (NOLOCK) ON CRW.UserSurveyOfferedAnswerID = SOA.UserSurveyOfferedAnswerID
                                                                                          AND SQ.UserSurveyQuestionID = SOA.UserSurveyQuestionID
                       WHERE CRW.RepliedDate BETWEEN @StartDate AND @EndDate
					 --  WHERE CRW.ReviewPeriodID IN(
      --                    SELECT TOP 1 ReviewPeriodID
      --                    FROM SurveyReviewPeriod WITH (NOLOCK)
					 --WHERE CAST(StartDate AS DATE) < CAST(GETDATE() AS DATE)
					 --ORDER BY StartDate DESC)
					 )
                  SELECT QuestionText,
                         ROUND(AVG(CAST(UserOfferedAnswerText AS decimal(5,2))), 2) AS ANSCOUNT,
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

