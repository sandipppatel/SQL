  
CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_CandidatesAndSurvey]   
 /*  
 Author  : Nehal.  
 Created On : 06/20/2021  
 Description : Get Candidates and Survey...  
 Parameters :   
 Exec [Beta_Usp_SPBoard_CandidatesAndSurvey]   
  @StartDate = '05/29/2022',   
  @EndDate = '06/04/2022',  
  @CompanyID =1  
 */  
 @StartDate DATETIME = NULL  
 ,@EndDate DATETIME = NULL  
 ,@CompanyID INT = 1  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
   SET @EndDate=DATEADD(ms, 86399997,@EndDate);  
    
    select SurveyOfferedAnswerID=SAM.SurveyAnswerMasterId,   
     OfferedAnswerText=SAM.AnswerText,
	 ISNULL(ans.UnsubscribeCounts, 0) As UnsubscribeCounts  
	 from surveymaster SM WITH(NOLOCK) 
  INNER JOIN surveysectionmaster SCM WITH(NOLOCK)
	ON SCM.surveymasterID=SM.surveymasterID 
  INNER JOIN Surveyquestionmaster SQM WITH(NOLOCK)
	ON SQM.SurveySectionMasterId=SCM.SurveySectionMasterId
 inner join SurveyAnswerMaster SAM WITH(NOLOCK)
	ON SAM.SurveyQuestionMasterId=SQM.SurveyQuestionMasterId

    LEFT JOIN (SELECT S.SurveyAnswerMasterId, COUNT(CM.CandidateID) AS UnsubscribeCounts   
       FROM SurveyResponse cc WITH(NOLOCK)  
		INNER JOIN CandidateMaster CM WITH(NOLOCK)
			ON CM.CandidateID=CC.MemberId
        INNER JOIN SurveyResponseTxn SRC WITH(NOLOCK)
			ON SRC.SurveyResponseId=CC.SurveyResponseId
        INNER JOIN SurveyAnswerMaster s WITH(NOLOCK) ON s.SurveyAnswerMasterId = SRC.SurveyAnswerMasterId  
       WHERE cc.SurveyMasterID = 4--- 15 --> on live   
	    AND SRC.SurveyQuestionMasterId=14
        AND cc.StartDateUtc BETWEEN  @StartDate AND @EndDate  
        AND CM.CompanyID = @CompanyID  
       GROUP BY S.SurveyAnswerMasterId  
       )ans on ans.SurveyAnswerMasterId = SAM.SurveyAnswerMasterId  
   where SM.surveymasterID=4
  UNION   
   SELECT 0,  
    'Total Candidates',Count(0)  
   FROM candidateMaster CM WITH(NOLOCK)  
   WHERE CM.Createddate BETWEEN  @StartDate AND @EndDate  
    AND CM.CompanyID = @CompanyID  
   
 SET NOCOUNT OFF  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

