CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_EmailSentList]     
/*    
Author  : Nehal    
Created On : 06/13/2022    
Description : SPBoard EmailSent details...............    
*/    
 @PageNo INT = 1    
 ,@PageSize INT = 20    
 ,@StartDate DATETIME = NULL    
 ,@EndDate DATETIME = NULL    
 ,@CompanyID INT=0    
 ,@udtAllREQparam [dbo].[AllRequirementIDsType] READONLY    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON    
     
  IF @PageSize IS NULL    
  BEGIN    
   SET @PageSize = 20    
  END    
      
  DECLARE @firstRecord INT    
  SET @firstRecord = (@pageNo - 1) * @pageSize     
    
  IF @StartDate IS NULL    
   BEGIN    
    SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))    
   END    
    
  IF @EndDate IS NULL    
   BEGIN    
    SET @EndDate = GETDATE()    
   END;    
    
  IF OBJECT_ID('tempdb..#TempResult') IS NOT NULL    
   BEGIN    
    DROP TABLE #TempResult;    
            END;    
  IF OBJECT_ID('tempdb..#FinalResult') IS NOT NULL    
   BEGIN    
    DROP TABLE #FinalResult;    
            END;    
  IF OBJECT_ID('tempdb..#AllReqIDs') IS NOT NULL    
   BEGIN    
    DROP TABLE #AllReqIDs;    
            END;    
       
  CREATE TABLE #AllReqIDs(RequirementID INT);    
  INSERT INTO #AllReqIDs SELECT RequirementID FROM @udtAllREQparam OPTION(RECOMPILE);    
    
  CREATE NONCLUSTERED INDEX [IX_#TempAllReqIDs]    
    ON #AllReqIDs ([RequirementID]);    
    
  CREATE TABLE #FinalResult(EmailToCandidateID INT,cnt int);    
  CREATE TABLE #TempResult(EmailToCandidateID INT);    
    
  INSERT INTO #TempResult(EmailToCandidateID)    
  SELECT ETC.EmailToCandidateID    
  FROM EmailToCandidate ETC WITH (NOLOCK)      
   INNER JOIN #AllReqIDs CAR WITH (NOLOCK) ON CAR.RequirementID=ETC.RequirementID    
   INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = ETC.UserID    
  WHERE ETC.CompanyID=@CompanyID    
   AND CAST( EmailSentDate AS DATE) BETWEEN  @StartDate AND  @EndDate     
  UNION     
  SELECT  ETC.EmailToCandidateID    
  FROM ArchiveDBData.Sourcepros.EmailToCandidate ETC WITH (NOLOCK)      
   INNER JOIN #AllReqIDs CAR WITH (NOLOCK) ON CAR.RequirementID=ETC.RequirementID    
   INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = ETC.UserID    
  WHERE ETC.CompanyID=@CompanyID    
   AND  CAST( EmailSentDate AS DATE) BETWEEN  @StartDate AND  @EndDate     
       
  INSERT INTO #FinalResult(EmailToCandidateID,cnt)    
  SELECT  EmailToCandidateID,COUNT(EmailToCandidateID) OVER() TotalCount    
  FROM #TempResult    
  ORDER BY EmailToCandidateID DESC Offset @firstRecord rows    
  FETCH NEXT @pageSize rows ONLY    
  OPTION (RECOMPILE);    
      
  SELECT     
   FR.cnt as  TotalCount    
   ,ETC.EmailToCandidateID    
   ,ETC.EmailTo as Email    
   ,ETC.EmailSubject    
   ,EmailSentDate=CONVERT(VARCHAR(12),ETC.EmailSentDate,101)    
   ,RM.RequirementCode    
   ,UM.DisplayUserName    
   ,RM.RequirementID               
  FROM #FinalResult FR    
   INNER JOIN  EmailToCandidate ETC WITH (NOLOCK) ON FR.EmailToCandidateID=ETC.EmailToCandidateID       
   INNER JOIN RequirementMaster RM WITH (NOLOCK)  ON ETC.RequirementID=RM.RequirementID          
   LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=ETC.UserID    
  UNION     
  SELECT     
   FR.cnt as  TotalCount    
   ,ETC.EmailToCandidateID    
   ,ETC.EmailTo as Email    
   ,ETC.EmailSubject    
   ,EmailSentDate=CONVERT(VARCHAR(12),ETC.EmailSentDate,101)    
   ,RM.RequirementCode    
   ,UM.DisplayUserName    
   ,RM.RequirementID       
  FROM #FinalResult  FR     
   INNER JOIN ArchiveDBData.Sourcepros.EmailToCandidate ETC WITH (NOLOCK) ON FR.EmailToCandidateID=ETC.EmailToCandidateID          
   INNER JOIN RequirementMaster RM WITH (NOLOCK) ON ETC.RequirementID=RM.RequirementID          
   LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=ETC.UserID    
       
  DROP TABLE #TempResult    
  DROP TABLE #FinalResult    
  DROP TABLE #AllReqIDs    
    
  SET NOCOUNT OFF    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;   
END

GO

