CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_GetInProgressCount]             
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
            
  SELECT InProgress =  COUNT(1)   
  FROM [dbo].[VW_OfferAccepted] vwoa --[VW_OnBorading]  -- Added This View for the actual Offer Accepted Count ON 24 Nov 2022  
   INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwoa.RequirementID  
  WHERE vwoa.ActionTakenDate BETWEEN  @StartDate AND @EndDate  
   	DROP TABLE #AllReqIDs;     
 SET NOCOUNT OFF            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

