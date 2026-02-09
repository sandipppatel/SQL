CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_GetHiredCount]             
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
  SET @EndDate=DATEADD(ms, 86399997,@EndDate);  
  
  SELECT Hired = COUNT(1)  
  FROM [dbo].[VW_Hired] vwh  
   INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwh.RequirementID  
  WHERE ActionTakenDate BETWEEN @StartDate AND @EndDate  
  
   	DROP TABLE #AllReqIDs;     
 SET NOCOUNT OFF            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

