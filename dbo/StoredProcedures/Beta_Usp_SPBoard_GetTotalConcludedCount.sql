
CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_GetTotalConcludedCount]               
 /*              
 Author  : Haresh Kyada.              
 Created On : 12/05/2025   
Update History:-    
Srno. UpdateBy		UpdatedOn					Comment    
1.  Srishti Gaur   6-June-2025   added a condition RST.StatusID not in (5,7,8,10,12,13,14,15) for mismatch issue 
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
              
   SELECT TotalConcluded = COUNT(1)    
  FROM [VW_Concluded] tempConcluded    
   INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
   INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = tempConcluded.RequirementID       
  WHERE tempConcluded.ActionTakenDate BETWEEN @StartDate AND @EndDate    
   AND tempConcluded.EmploymentProjectStatusMasterID NOT IN (1,10,11)    
   AND RST.StatusID not in (5,7,8,10,12,13,14,15)       
     
    DROP TABLE #AllReqIDs;       
 SET NOCOUNT OFF              
 END TRY              
 BEGIN CATCH              
  EXEC uspErrorHandling              
 END CATCH;              
END

GO

