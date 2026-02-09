
CREATE FUNCTION [dbo].[UDF_GetUserRequirementSurveyAnsPer]  (  
---DECLARE   
@UserID  INT  =  0 --350  
 ,@StartDate Datetime =   NULL ---'2017-03-01'   
 ,@EndDate Datetime  = NULL  ---'2017-03-31'  
 )  
RETURNS DECIMAL(5,2)   
AS  
BEGIN  
DECLARE @SurResultAnsPer DECIMAL(5,2) = 0.0  
  DECLARE @SubmissionSurveyMasterID INT = 0;
	SELECT @SubmissionSurveyMasterID = KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText = 'Survey.Submission' 


  ;WITH FilteredSurveyResponse AS (
    SELECT SurveyResponseId, StartDateUtc
    FROM dbo.SurveyResponse WITH(NOLOCK)
    WHERE SurveyMasterID = @SubmissionSurveyMasterID
      AND StartDateUtc >= @StartDate
      AND StartDateUtc <= @EndDate
)
, FilteredMultipleSelection AS (
    SELECT SelectionID, ActionTakenDate, ActionTaken
    FROM MultipleSelection ms WITH(NOLOCK)
    WHERE ActionTaken = 3
	AND EXISTS(Select 1 from FilteredSurveyResponse SR  where CAST(SR.StartDateUtc AS DATE) = CAST(MS.ActionTakenDate AS DATE))
)
, SurveyStats AS (
    SELECT 
        CSCMT.UserID,
        COUNT(1) AS TotalQuestions,
        SUM(CASE WHEN SAM.AnswerText LIKE 'No%' THEN 0 ELSE 1 END) AS PositiveYesCount
    FROM  
        FilteredSurveyResponse AS SR WITH(NOLOCK)
        INNER JOIN SurveyResponseTxn SRT WITH(NOLOCK) ON SR.SurveyResponseId = SRT.SurveyResponseId
        LEFT JOIN CandidateSurveyTxn CST WITH(NOLOCK) ON CST.SurveyResponseId = SR.SurveyResponseId
        LEFT JOIN CandidateSurveyCaseMasterTxn CSCMT WITH(NOLOCK) ON CSCMT.CandidateSurveyTxnID = CST.CandidateSurveyTxnID
        --LEFT JOIN dbo.UserMaster AS UM ON CSCMT.UserID = UM.UserID
        INNER JOIN dbo.SurveyAnswerMaster AS SAM WITH(NOLOCK)
            ON SRT.SurveyQuestionMasterID = SAM.SurveyQuestionMasterID
            AND SRT.SurveyAnswerMasterId = SAM.SurveyAnswerMasterId
    INNER JOIN SurveySelectionTxn SST WITH(NOLOCK)ON SST.SurveyResponseId = SR.SurveyResponseId
	INNER JOIN FilteredMultipleSelection fs WITH(NOLOCK)ON SST.SelectionID =  FS.SelectionID	
    WHERE 
        CSCMT.UserID = @UserID          
         
    GROUP BY CSCMT.UserID
)

SELECT 
    --SS.UserID,
    --SS.TotalQuestions,
    --SS.PositiveYesCount,
    @SurResultAnsPer = CASE 
        WHEN SS.TotalQuestions > 0 
        THEN (CAST(SS.PositiveYesCount AS FLOAT) / SS.TotalQuestions) * 100 
        ELSE 0 
    END    
FROM 
    SurveyStats AS SS;

    RETURN @SurResultAnsPer  
  
END

GO

