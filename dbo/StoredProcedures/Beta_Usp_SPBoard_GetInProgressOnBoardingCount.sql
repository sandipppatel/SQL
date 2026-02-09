CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_GetInProgressOnBoardingCount]             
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
            
 SELECT InProgressOnBoarding =  COUNT(1)   
  FROM [dbo].[VW_OnBorading] vwob  
   INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwob.RequirementID  
  WHERE vwob.ActionTakenDate BETWEEN  @StartDate AND @EndDate -- Added This Condition for filter Date wise Count ON 24 Nov 2022  
  
   	DROP TABLE #AllReqIDs;     
 SET NOCOUNT OFF            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

