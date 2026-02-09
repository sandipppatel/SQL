
CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_GetInterviewRequestCount]             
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
            
     
  IF Object_ID('tempdb..#TempInterview')IS not null      
  BEGIN      
 DROP TABLE #TempInterview;      
  END       
      
  CREATE Table #TempInterview(RequirementID int, ActionTakenDate date, InterviewTakenDate date, InterviewResultID int, ActionTakenByUserID int, StatusID  int)            
  INSERT INTO #TempInterview            
   SELECT v.RequirementID, ActionTakenDate, InterviewTakenDate, InterviewResultID, ActionTakenByUserID, StatusID            
   FROM [dbo].[VW_Interview] v WITH(NOLOCK)       
 INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = v.RequirementID                 
 WHERE  CAST(v.ActionTakenDate AS DATE)  BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE)          
          AND Statusid not in (5,7,8,10,12,13,14,15)       
            
          
       
  CREATE NONCLUSTERED INDEX [IX_TempInterview_RequirementID_12312313123]      
  ON #TempInterview ([InterviewResultID],[InterviewTakenDate],[StatusID])      
  INCLUDE (RequirementID);        
            
  SELECT Interview = COUNT(1)            
  FROM #TempInterview tempInterview            
    INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempInterview.RequirementID                 
 WHERE (CAST(tempInterview.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE))             
       AND Statusid not in (5,7,8,10,12,13,14,15)  -- CABID:10493 and CABID:10533    
	 DROP table #TempInterview
	 DROP Table #AllReqIDs
 SET NOCOUNT OFF            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

