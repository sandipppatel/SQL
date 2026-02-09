
CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_GetInterviewPendingCount]             
 /*            
 Author  : Haresh Kyada.            
 Created On : 12/05/2025 
 */            
 @StartDate DATETIME = NULL            
 ,@EndDate DATETIME = NULL            
 ,@CompanyID INT = 0            
 ,@udtAllREQparam [dbo].[AllRequirementIDsType] READONLY            
AS            
BEGIN            
 BEGIN TRY            
  SET NOCOUNT ON;            
               
  CREATE TABLE #AllReqIDs(RequirementID INT);            
  INSERT INTO #AllReqIDs SELECT RequirementID FROM @udtAllREQparam OPTION(RECOMPILE);            
            
  CREATE NONCLUSTERED INDEX [IX_#TempAllReqIDs] ON #AllReqIDs ([RequirementID]);            
            
   SELECT InterviewPending = COUNT(1)            
   FROM [dbo].[VW_Interview] tempInterview            
    INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempInterview.RequirementID                 
  WHERE tempInterview.InterviewResultID = 1 ----- Pending            
 AND CAST(tempInterview.InterviewTakenDate as DATE) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE)           
   AND Statusid not in (5,7,8,10,12,13,14,15)  -- CABID:10493 and CABID:10533   
    DROP Table #AllReqIDs
 SET NOCOUNT OFF            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

