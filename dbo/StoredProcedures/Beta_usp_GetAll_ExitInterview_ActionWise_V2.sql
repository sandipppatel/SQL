
CREATE PROCEDURE [dbo].[Beta_usp_GetAll_ExitInterview_ActionWise_V2]    
 -- =============================================    
 -- Author  : Ravisha Joshi     
 -- Create date : 19 Jan 2024    
 -- Description : Get All Exit Interview info    
 --Parameters : Exec [Beta_usp_GetAll_ExitInterview_ActionWise] 1250959, 0,49,0,1   
   
--SRno.   UpdatedBy      UpdatedOn     Comments  
--1.   Brajesh    20-Apr-2025     Removed or condition from @SurveyMasterId  
-- =============================================    
@CandidateID INT=0,    
@SurveyTypeMasterId AS INT = NULL,    
@SurveyMasterId AS INT = NULL,    
@SurveySectionMasterId AS INT = NULL,    
@CompanyID TINYINT = 1    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
  IF @CompanyID IS NULL OR @CompanyID=0    
   BEGIN     
    SET @CompanyID=1    
   END    
  IF @SurveyTypeMasterId IS NULL OR @SurveyTypeMasterId = 0    
   BEGIN    
    SET @SurveyTypeMasterId = NULL;    
   END     
    
  IF @SurveyMasterId IS NULL OR @SurveyMasterId=0    
   BEGIN    
    SET @SurveyMasterId = NULL;    
   END     
    
  SELECT     
   SQM.CompanyID      
   ,ssm.SurveySectionMasterId     
   ,ssm.SectionName    
   ,SQM.SurveyQuestionMasterID    
   ,SQM.QuestionText    
   ,SAM.SurveyAnswerMasterID    
   ,SAM.AnswerText    
   ,SIT.SurveyInputTypeName    
   ,sm.SurveyMasterId    
   ,SRT.OtherResponse AS RepliedWithOtherText    
   ,SRT.SurveyAnswerMasterId    
  FROM dbo.SurveyQuestionMaster SQM WITH(NOLOCK)     
  INNER JOIN SurveySectionMaster ssm WITH(NOLOCK)    
   ON sqm.SurveySectionMasterId = ssm.SurveySectionMasterId    
  LEFT JOIN dbo.SurveyAnswerMaster SAM WITH(NOLOCK)    
   ON SAM.SurveyQuestionMasterID = SQM.SurveyQuestionMasterID       
  INNER JOIN dbo.SurveyInputTypes SIT WITH(NOLOCK)     
   ON SIT.SurveyInputTypeID = SQM.SurveyInputTypeID    
  INNER JOIN SurveyMaster sm WITH(NOLOCK)     
   ON sm.SurveyMasterId = ssm.SurveyMasterID      
  INNER JOIN SurveyTypeMaster stm WITH(NOLOCK)    
   ON sm.SurveyTypeMasterId = stm.SurveyTypeMasterId     
  LEFT JOIN SurveyResponse SR WITH(NOLOCK)    
   ON SR.SurveyMasterID = SM.SurveyMasterId AND SR.MemberId = @CandidateID     
  LEFT JOIN SurveyResponseTxn SRT WITH(NOLOCK)    
   ON SRT.SurveyResponseId = SR.SurveyResponseId AND SRT.SurveyQuestionMasterId = sqm.SurveyQuestionMasterId     
  WHERE SQM.CompanyID = @CompanyID     
  AND ((@SurveyTypeMasterId IS NOT NULL AND stm.SurveyTypeMasterId = @SurveyTypeMasterId)     
   OR (@SurveyTypeMasterId IS NULL AND 1 = 1))    
  AND sm.SurveyMasterId = @SurveyMasterId       
  ORDER BY SQM.SurveyQuestionMasterID ASC     
      
  OPTION (RECOMPILE);    
 END TRY    
    
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

