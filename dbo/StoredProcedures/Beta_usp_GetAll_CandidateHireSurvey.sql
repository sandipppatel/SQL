CREATE PROCEDURE [Beta_usp_GetAll_CandidateHireSurvey]      
 -- =============================================      
 -- Author  : Shailesh Desai      
 -- Create date : 21 May 2024      
 -- Description : Get All Candidate Hire Survey 30 60 90 Days      
 --Parameters : Exec [Beta_usp_GetAll_CandidateHireSurvey] 1250959, 0,49,0,1      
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
      
  DECLARE @SurveyMasterFilterID varchar(50) = null      
   SELECT @SurveyMasterFilterID = KeyValue  FROM AppConfig WHERE KeyText = 'Survey.AfterCandidateHireKeyID' AND CompanyID = 1                    
      
 DECLARE @IDs TABLE (ID INT)    
 INSERT INTO @IDs (ID)    
 SELECT CAST(Item AS INT)    
 FROM dbo.fn_SplitString(@SurveyMasterFilterID, ',')    
    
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
   ,SRT.SurveyAnswerMasterId AS SurveyAnswerMasterIds      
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
  INNER JOIN SurveyResponse SR WITH(NOLOCK)      
   ON SR.SurveyMasterID = SM.SurveyMasterId AND SR.MemberId = @CandidateID       
  INNER JOIN SurveyResponseTxn SRT WITH(NOLOCK)      
   ON SRT.SurveyResponseId = SR.SurveyResponseId AND SRT.SurveyQuestionMasterId = sqm.SurveyQuestionMasterId       
  WHERE SQM.CompanyID = @CompanyID       
  AND ((@SurveyTypeMasterId IS NOT NULL AND stm.SurveyTypeMasterId = @SurveyTypeMasterId)       
   OR (@SurveyTypeMasterId IS NULL AND 1 = 1))      
  AND ((@SurveyMasterId IS NOT NULL AND sm.SurveyMasterId IN(SELECT ID FROM @IDs))       
   OR (@SurveyMasterId IS NULL AND 1 = 1))     
  AND SAM.SurveyAnswerMasterID IS NOT NULL    
  ORDER BY SQM.SurveyQuestionMasterID ASC       
        
  OPTION (RECOMPILE);      
 END TRY      
      
 BEGIN CATCH      
  EXEC dbo.Usperrorhandling      
 END CATCH;      
END

GO

