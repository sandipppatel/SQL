CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_GetEmailCount]             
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
            
  SELECT EmailSent =COUNT(temp.EmailToCandidateID)            
  FROM (            
		SELECT  ETC.EmailToCandidateID            
		FROM EmailToCandidate ETC WITH (NOLOCK)            
			LEFT JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=ETC.UserID            
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID=ETC.RequirementID            
		WHERE ETC.CompanyID=@CompanyID            
			AND CAST(EmailSentDate as date) BETWEEN  CAST(@StartDate as date) AND CAST(@EndDate as date)          
   UNION            
		SELECT  ETC.EmailToCandidateID            
        FROM ArchiveDBData.Sourcepros.EmailToCandidate ETC WITH (NOLOCK)            
			LEFT JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=ETC.UserID            
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID=ETC.RequirementID            
		WHERE ETC.CompanyID=@CompanyID            
			AND CAST(EmailSentDate as date) BETWEEN  CAST(@StartDate as date) AND CAST(@EndDate as date)          
   )as temp 
   
	DROP TABLE #AllReqIDs;            
	      
            
 SET NOCOUNT OFF            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

