
CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_GetReadyToSubmitCount]             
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
            
  IF Object_ID('tempdb..#TempSubmission')IS not null      
  BEGIN      
 DROP TABLE #TempSubmission;      
  END          
            
  CREATE Table #TempSubmission(RequirementID int, ActionTakenDate date, ActionTakenByUserID int, SubmissionStatus int, StatusID int, IntensityStatusID int )            
  INSERT INTO #TempSubmission            
   SELECT V.RequirementID, V.ActionTakenDate, V.ActionTakenByUserID, V.SubmissionStatus , V.StatusID, V.IntensityStatusID            
   FROM [dbo].[VW_Submission] V  WITH(NOLOCK)          
   INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = V.RequirementID            
    WHERE CAST(v.ActionTakenDate AS DATE ) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE)        
      AND Statusid not in (5,7,8,10,12,13,14,15)      
        
        
  CREATE NONCLUSTERED INDEX [IX_VwTempSubmission_RequirementID]      
  ON #TempSubmission (RequirementID);      
      
      
      
  SELECT ReadyToSubmit = COUNT(1)            
  FROM #TempSubmission tempSubmission               
   INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempSubmission.RequirementID            
  WHERE (tempSubmission.SubmissionStatus = 1 and IntensityStatusID  = 6)            
   AND CAST(tempSubmission.ActionTakenDate AS DATE) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE)          
   AND Statusid not in (5,7,8,10,12,13,14,15)  -- CABID:10493 and CABID:10533               
                DROP Table #AllReqIDs
				drop table #TempSubmission
 SET NOCOUNT OFF            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

