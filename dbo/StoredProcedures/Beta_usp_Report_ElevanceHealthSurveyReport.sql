CREATE PROCEDURE [Beta_usp_Report_ElevanceHealthSurveyReport]  
-- =============================================  
-- Author  : Ravisha Joshi  
-- Create date : 11-June-2024  
-- Description : Get summary of survey filled by Users in Health Elevance.   
-- Parameters : Exec [Beta_usp_Report_UserSurveySummaryForGraphV3]  1,20  
-- =============================================  
@PageNo   INT = 1,  
@PageSize INT = 20,  
@StartDate DATETIME = NULL --N'2017-05-15'  
,@EndDate DATETIME = NULL  --N'2017-05-31'  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
  
             DECLARE @SurveyTypeMasterID INT =  (SELECT KeyValue FROM AppConfig WHERE KeyText = 'Survey.JobInterest.SurveyTypeMasterId' AND CompanyID = 1);  
  
			--Get all sections 
			 SELECT SurveySectionMasterId, 
					SectionName 
			   FROM dbo.SurveyMaster AS SM WITH(NOLOCK) 
					INNER JOIN dbo.SurveySEctionMaster AS SSM WITH(NOLOCK) ON SSM.SurveyMasterId = SM.SurveyMasterId 		  
              WHERE SM.SurveyTypeMasterId = @SurveyTypeMasterID;

			--Get all questions
			 SELECT SQM.SurveyQuestionMasterId ,
					SQM.QuestionText
					--SAM.AnswerText,
					--SAM.SurveyAnswerMasterId 
			   FROM dbo.SurveyMaster AS SM WITH(NOLOCK) 
					INNER JOIN dbo.SurveySEctionMaster AS SSM WITH(NOLOCK) ON SSM.SurveyMasterId = SM.SurveyMasterId 
					inner join dbo.SurveyQuestionMaster AS SQM WITH (NOLOCK) ON SSM.SurveySectionMasterID = SQM.SurveySectionMasterID
                   -- LEFT JOIN dbo.SurveyAnswerMaster AS SAM WITH (NOLOCK) ON SQM.SurveyQuestionMasterId = SAM.SurveyQuestionMasterId 
              WHERE SM.SurveyTypeMasterId = @SurveyTypeMasterID;

			--Get all answers
			 SELECT distinct SAM.AnswerText--,SAM.SurveyAnswerMasterId 
			   FROM dbo.SurveyMaster AS SM WITH(NOLOCK) 
					INNER JOIN dbo.SurveySEctionMaster AS SSM WITH(NOLOCK) ON SSM.SurveyMasterId = SM.SurveyMasterId 
					inner join dbo.SurveyQuestionMaster AS SQM WITH (NOLOCK) ON SSM.SurveySectionMasterID = SQM.SurveySectionMasterID
                    LEFT JOIN dbo.SurveyAnswerMaster AS SAM WITH (NOLOCK) ON SQM.SurveyQuestionMasterId = SAM.SurveyQuestionMasterId 
              WHERE SM.SurveyTypeMasterId = @SurveyTypeMasterID;
			  

			-- Calculate the total number of responses for each answer type
			WITH TotalResponses AS (
				SELECT 
					SRT.SurveyQuestionMasterId,
					COUNT(SRT.SurveyQuestionMasterId) AS ResponseCount
				FROM dbo.SurveyResponseTxn AS SRT
				INNER JOIN dbo.SurveyResponse AS SR ON SRT.SurveyResponseId = SR.SurveyResponseId
				INNER JOIN dbo.SurveyMaster AS SM ON SR.SurveyMasterID = SM.SurveyMasterId
				WHERE SM.SurveyTypeMasterId = @SurveyTypeMasterID
				-- Optional: Add date range filter if required
				-- AND CAST(SR.StartDateUtc AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
				GROUP BY SRT.SurveyQuestionMasterId
			),
			AnswerResponceCount AS (
				SELECT 
					SurveyQuestionMasterId,
					SRT.OtherResponse,
					COUNT(SRT.OtherResponse) AS AnswerResponseCount
				FROM dbo.SurveyResponseTxn AS SRT
				INNER JOIN dbo.SurveyResponse AS SR ON SRT.SurveyResponseId = SR.SurveyResponseId
				INNER JOIN dbo.SurveyMaster AS SM ON SR.SurveyMasterID = SM.SurveyMasterId
				WHERE SM.SurveyTypeMasterId = @SurveyTypeMasterID
				-- Optional: Add date range filter if required
				-- AND CAST(SR.StartDateUtc AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
				GROUP BY SRT.SurveyQuestionMasterId, OtherResponse
			),
			AnswerTypes AS (
				SELECT 'Unsure' AS OtherResponse UNION ALL
				SELECT 'Like' UNION ALL
				SELECT 'Dislike' UNION ALL
				SELECT 'Strongly Like' UNION ALL
				SELECT 'Strongly Dislike'
			)

			-- Calculate the percentage for each answer type
			SELECT 
				ARC.SurveyQuestionMasterId,
				AT.OtherResponse AS SurveyAnswer,
				ISNULL(ARC.AnswerResponseCount, 0) AS ANSCOUNT,	
				ISNULL(TR.ResponseCount, 0) AS TotalResponseCount,
				CAST(ISNULL((ARC.AnswerResponseCount * 100.0 / NULLIF(TR.ResponseCount, 0)), 0) AS decimal(5,0)) AS ANSCOUNTPercentage
			FROM AnswerResponceCount ARC
			LEFT JOIN TotalResponses TR ON TR.SurveyQuestionMasterId = ARC.SurveyQuestionMasterId
			LEFT JOIN AnswerTypes AT ON AT.OtherResponse = ARC.OtherResponse
			ORDER BY ARC.SurveyQuestionMasterId;

       END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

