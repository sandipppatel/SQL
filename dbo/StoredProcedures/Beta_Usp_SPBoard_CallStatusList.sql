CREATE PROCEDURE [Beta_Usp_SPBoard_CallStatusList]  
/*  
Author  : Nehal  
Created On : 06/11/2022  
Description : SPBoard CallStatus List...............  
*/  
 @PageNo INT = 1  
 ,@PageSize INT = 10  
 ,@StartDate DATETIME = NULL  
 ,@EndDate DATETIME = NULL  
 ,@CompanyID INT=0  
 ,@udtAllREQparam [dbo].[AllRequirementIDsType] READONLY  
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
    
  CREATE TABLE #AllReqIDs(RequirementID INT);  
  INSERT INTO #AllReqIDs SELECT RequirementID FROM @udtAllREQparam OPTION(RECOMPILE);  
  
  CREATE NONCLUSTERED INDEX [IX_#TempAllReqIDs]  
    ON #AllReqIDs ([RequirementID]);  
  
  SELECT COUNT(cct.CandidateCallConversationTxnID) OVER () TotalCount  
   ,RM.RequirementCode  
   ,ISNULL(NULLIF(CONCAT (cm.FirstName,' ',NULLIF(CONCAT (cm.LastName,' '), ' ')), ''), cm.EMAIL) AS CandidateName  
   ,CCT.ContactNumber  
   ,cct.RequirementID  
   ,cct.CandidateID  
   ,um.DisplayUserName  
   ,CandidateCallConversationDate=(convert(varchar(12),cct.CandidateCallConversationDate,101))  
   ,cc.CallSummary  
  FROM dbo.CandidateCallConversationTxn CCT WITH (NOLOCK)  
   INNER JOIN CallConversation Cc WITH (NOLOCK) ON cc.CallConversationID = cct.CallConversationID  
   INNER JOIN CandidateMaster CM WITH (NOLOCK) ON cm.CandidateID = cct.CandidateID  
   INNER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = cct.RequirementID  
   INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = CCT.UserID  
   INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID=cct.RequirementID  
  WHERE CCT.CompanyID=@CompanyID  
   AND CAST(cct.CandidateCallConversationDate AS DATE)   
   BETWEEN CAST(ISNULL(@StartDate, cct.CandidateCallConversationDate) AS DATE)  
   AND CAST(ISNULL(@EndDate, cct.CandidateCallConversationDate) AS DATE)  
  ORDER BY cct.CandidateCallConversationTxnID ASC   
  Offset @firstRecord ROWS  
  
  FETCH NEXT @pageSize ROWS ONLY  
  OPTION (RECOMPILE);  
  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

