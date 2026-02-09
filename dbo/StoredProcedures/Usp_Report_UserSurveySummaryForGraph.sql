
CREATE PROCEDURE [Usp_Report_UserSurveySummaryForGraph]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 28-03-2017
-- Description	: Get summary of User completed survey for Graph. 
-- Parameters	: Exec [usp_Report_UserSurveySummaryForGraph]  1,20
-- =============================================

@PageNo   INT = NULL,
@PageSize INT = NULL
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
                           INNER JOIN dbo.UserSurveyOfferedAnswer AS SOA WITH (NOLOCK) ON CRW.UserSurveyOfferedAnswerID = SOA.UserSurveyOfferedAnswerID
                                                                                          AND SQ.UserSurveyQuestionID = SOA.UserSurveyQuestionID
                      WHERE CRW.ReviewPeriodID = 5)
                  SELECT QuestionText,
                         ROUND(AVG(CAST(UserOfferedAnswerText AS decimal(5,2))), 2) AS ANSCOUNT,
                         COUNT(0) OVER() AS TotalCount
                  FROM T
                  GROUP BY QuestionText
                  ORDER BY QuestionText;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

