CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_GetNotHiredDueToCovidCount]             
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
            
   SELECT NotHiredDueToCovid = COUNT(1)   
  FROM VW_NotHired vwnh  
   INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwnh.RequirementID  
  WHERE (vwnh.ReasonForNotHiredID=11) AND vwnh.ActionTakenDate BETWEEN  @StartDate AND @EndDate

  
  
   	DROP TABLE #AllReqIDs;     
 SET NOCOUNT OFF            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

