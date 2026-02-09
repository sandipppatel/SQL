CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_GetCallCount]             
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
            
  DECLARE @Calls INT            
	   
              
	SELECT @Calls = COUNT(0)            
		FROM dbo.CandidateCallConversationTxn  CCT WITH (NOLOCK)            
		INNER JOIN CallConversation Cc WITH (NOLOCK) ON cc.CallConversationID = cct.CallConversationID         
		INNER JOIN CandidateMaster CM WITH (NOLOCK) ON cm.CandidateID = cct.CandidateID          
		INNER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = cct.RequirementID          
		INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=CCT.UserID            
		INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID=CCT.RequirementID            
	WHERE CCT.CompanyID=@CompanyID            
		AND CAST(CandidateCallConversationDate as date) BETWEEN  CAST(@StartDate as date) AND CAST(@EndDate as date)          
          
      SELECT @Calls as Calls      
	DROP TABLE #AllReqIDs;            
	
 SET NOCOUNT OFF            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

