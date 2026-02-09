
CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_GetProspectiveCount]             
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
            
  SELECT Prospective = COUNT(1)             
 FROM [dbo].[VW_UnderReview] vwp WITH(NOLOCK)           
    INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwp.RequirementID            
  WHERE CAST(vwp.ActionTakenDate AS DATE ) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE)          
   AND vwp.Statusid not in (5,7,8,10,12,13,14,15) -- CABID:10493 and CABID:10533              
	DROP TABLE #AllReqIDs;               
            
 SET NOCOUNT OFF            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

