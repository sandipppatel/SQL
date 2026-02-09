CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_GetInterviewCompletedCount]             
/*            
-- Author  : Haresh Kyada.            
-- Created On : 12/05/2025 

-- Changes History
-- Srno       Updated On              Updated By           Desc
-- 1          26Aug2025           Sandip Patel        Commented Old Code and new code added
--                                                    Execution Timeout Expired. The timeout period elapsed prior to completion 
--                                                        of the operation or the server is not responding.
--
DECLARE
*/
  @StartDate    DATETIME = NULL            
 ,@EndDate      DATETIME = NULL            
 ,@CompanyID    INT = 0            
 ,@udtAllREQparam [dbo].[AllRequirementIDsType] READONLY            
AS            
BEGIN            
 BEGIN TRY            
  SET NOCOUNT ON;            
        
  --CREATE TABLE #AllReqIDs(RequirementID INT);            
  --INSERT INTO #AllReqIDs SELECT RequirementID FROM @udtAllREQparam OPTION(RECOMPILE);            
            
  --CREATE NONCLUSTERED INDEX [IX_#TempAllReqIDs] ON #AllReqIDs ([RequirementID]);            
  --   SELECT InterviewCompleted = COUNT(1)            
  --FROM [dbo].[VW_Interview] tempInterview          
  --INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempInterview.RequirementID                 
  --  --INNER JOIN #AllUsersByLocation UL WITH(NOLOCK) ON UL.UserID = tempInterview.ActionTakenByUserID            
  --WHERE tempInterview.InterviewResultID = 3 ----- Completed            
  -- AND CAST(tempInterview.InterviewTakenDate as DATE) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE)           
  -- AND Statusid not in (5,7,8,10,12,13,14,15) -- CABID:10493 and CABID:10533 
  --DROP Table #AllReqIDs

  SELECT InterviewCompleted = COUNT(1)            
    FROM [dbo].[VW_Interview] tempInterview  WITH(NOLOCK)          
    INNER JOIN @udtAllREQparam CAR ON CAR.RequirementID = tempInterview.RequirementID                 
  WHERE tempInterview.InterviewResultID = 3 ----- Completed            
    AND CAST(tempInterview.InterviewTakenDate as DATE) 
            BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE)           
    AND Statusid not in (5,7,8,10,12,13,14,15) ----- CABID:10493 and CABID:10533 
 
 SET NOCOUNT OFF            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

