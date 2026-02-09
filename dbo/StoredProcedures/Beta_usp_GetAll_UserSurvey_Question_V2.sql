CREATE PROCEDURE [Beta_usp_GetAll_UserSurvey_Question_V2] 
-- =============================================  
-- Author  : Ravisha Joshi  
-- Create date : 18 Jan 2024  
-- Description : Get All SP User Survey Question with Answers.  
--Parameters : Exec [Beta_usp_GetAll_UserSurvey_Question_V2] 1,0,1,51  
-- =============================================  
 @PageNo INT = 1  
,@PageSize INT = 20  
,@CompanyID TINYINT=1  
,@SurveyMasterId AS INT = 9  
,@SurveySectionMasterId AS INT = NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;   
  
  --DECLARE @SurveyTitle nvarchar(512)  
  
 -- SELECT @SurveyTitle = Name FROM SurveyMaster WITH(NOLOCK) WHERE SurveyMasterId = @SurveyMasterId  
      
  SELECT SurveyQuestionMasterID = SurveyQuestionMasterID   
   ,QuestionText = QuestionText
   ,SurveyAnswerMasterID = ( Select surveyanswermasterid from SurveyAnswerMaster where SurveyQuestionMasterId = sqm.SurveyQuestionMasterId and AnswerText = 10 )
   FROM SurveyQuestionMaster sqm WITH(NOLOCK)  
   INNER JOIN SurveySectionMaster ssm WITH(NOLOCK) ON ssm.SurveySectionMasterId = sqm.SurveySectionMasterId  
   INNER JOIN SurveyMaster sm WITH(NOLOCK) ON sm.SurveyMasterId = ssm.SurveyMasterID  
   WHERE sm.CompanyID = @CompanyID AND sm.SurveyMasterID = @SurveyMasterId  
                           
  SELECT  SurveyInputTypeName = SIT.SurveyInputTypeName,  
    SurveyQuestionMasterID = sqm.SurveyQuestionMasterId,   
    QuestionText = sqm.QuestionText,   
                SurveyAnswerMasterID = sam.SurveyAnswerMasterID,    
    AnswerText = sam.AnswerText  
  FROM   SurveyQuestionMaster sqm  WITH(NOLOCK)  
  LEFT JOIN SurveySectionMaster ssm WITH(NOLOCK)  
   ON ssm.SurveySectionMasterId = sqm.SurveySectionMasterId   
  INNER JOIN SurveyMaster sm WITH(NOLOCK)   
   ON sm.SurveyMasterId = ssm.SurveyMasterID  
  LEFT JOIN SurveyAnswerMaster sam WITH(NOLOCK)  
   ON sam.SurveyQuestionMasterId = sqm.SurveyQuestionMasterId   
  INNER JOIN SurveyInputTypes SIT WITH(NOLOCK)  
   ON sqm.SurveyInputTypeID = SIT.SurveyInputTypeID  
  WHERE sam.SurveyAnswerMasterId IS NOT NULL  
   AND sqm.CompanyID = @CompanyID  
   AND sm.SurveyMasterId = @SurveyMasterId  
  ORDER BY  sqm.SurveyQuestionMasterId,  
   sam.SurveyAnswerMasterId  ASC   
  
  SELECT ReviewPeriodID  
   ,ReviewPeriodText  
   ,StartDate  
   ,EndDate  
   ,ReviewStartFrom  
   ,ReviewEndTo   
   --,@SurveyTitle AS SurveyTitle  
  FROM SurveyReviewPeriod WITH(NOLOCK)  
  WHERE CAST(GETDATE() AS DATE)   
   BETWEEN CAST(StartDate AS DATE) AND CAST(EndDate AS DATE)  
  
  
  OPTION (RECOMPILE);  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

