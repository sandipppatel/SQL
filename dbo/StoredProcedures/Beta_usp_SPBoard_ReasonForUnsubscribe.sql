  
CREATE PROCEDURE [dbo].[Beta_usp_SPBoard_ReasonForUnsubscribe]  
/*  
Author  : Nehal  
Created On : 06/21/2020  
Description : Unsubscribe...............  
*/  
 @PageNo INT = 1  
 ,@PageSize INT = 10  
 ,@StartDate DATETIME = NULL  
 ,@EndDate DATETIME = NULL  
 ,@SurveyOfferedAnswerID int=0  
 ,@CompanyID INT=0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON  
  
  IF @PageSize IS NULL  
  BEGIN  
   SET @PageSize = 10  
  END  
  
  DECLARE @firstRecord INT  
  
  SET @firstRecord = (@pageNo - 1) * @PageSize  
  
  IF @StartDate IS NULL  
   BEGIN  
    SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))  
   END  
  
  IF @EndDate IS NULL  
   BEGIN  
    SET @EndDate = GETDATE()  
   END;  
  ELSE  
   BEGIN  
    SET @EndDate = DATEADD(DD, 1, @EndDate);  
   END;  
    
    
  ;with tmp as(  
   SELECT --COUNT(distinct cc.CandidateID) OVER () TotalCount,   
   row_number() over(partition by  CM.candidateID order by CM.candidateID desc) rowNum   
   ,ISNULL(NULLIF(CONCAT (cm.FirstName,' ',NULLIF(CONCAT (cm.LastName,' '), ' ')), ''), cm.EMAIL) AS CandidateName  
   ,cm.CandidateID As CandidateID  
   ,s.AnswerText As OfferedAnswerText  
   ,RepliedDate=(convert(varchar(12),cc.StartDateUtc,101))  
       FROM SurveyResponse cc WITH(NOLOCK)  
		INNER JOIN CandidateMaster CM WITH(NOLOCK)
			ON CM.CandidateID=CC.MemberId
        INNER JOIN SurveyResponseTxn SRC WITH(NOLOCK)
			ON SRC.SurveyResponseId=CC.SurveyResponseId
        INNER JOIN SurveyAnswerMaster s WITH(NOLOCK) 
		ON s.SurveyAnswerMasterId = SRC.SurveyAnswerMasterId  
       WHERE cc.SurveyMasterID = 4--- 15 --> on live   
	    AND SRC.SurveyQuestionMasterId=14 --on db
       AND S.SurveyAnswerMasterId=@SurveyOfferedAnswerID
		AND cc.StartDateUtc BETWEEN  @StartDate AND @EndDate  
        AND CM.CompanyID = @CompanyID  
  )  
    
  SELECT COUNT(CandidateID) OVER () TotalCount  
  ,* FROM TMP

  ORDER BY CandidateID DESC
 
     OFFSET @firstRecord ROWS

		FETCH NEXT @pageSize ROWS ONLY
		
  OPTION (RECOMPILE);  
  
  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

