


CREATE PROCEDURE [Beta_Usp_WriteWithAI_Report]               
-- =============================================                
-- Author      : Brijesh Dixit               
-- Create date : 10-01-2025          
-- Description : Beta_Usp_WriteWithAI_Report                 
--EXEC [Beta_Usp_WriteWithAI_Report] @StartDate='2023-12-03',@EndDate='2024-12-03'                
-- ==============================================               
--DECLARE              
    @StartDate DATETIME      = NULL,                
    @EndDate DATETIME        = NULL,                
    @PageNo INT              = 1,                
    @PageSize INT            = 2000,              
    @Active    BIT           = 1,             
    @LogInUserID INT         = NULL,              
    @UserIDs   varchar(max)  = NULL,              
    @IsExport BIT            = 0                
AS                
BEGIN                
    BEGIN TRY                
        -- Prevent extra result sets                
        SET NOCOUNT ON;                
              
  if @UserIDs is null or  @UserIDs=''                  
   begin                   
    set @UserIDs = @LogInUserID                  
   end              
            
   IF OBJECT_ID('tempdb..#Users') IS NOT NULL                  
   BEGIN                  
    DROP TABLE #Users                  
   END                  
                  
   CREATE TABLE #Users(UserID int)                  
                  
   INSERT INTO   #Users(UserID)                  
   SELECT DATA FROM [dbo].[Split]( @UserIDs,',')                  
   Option(maxrecursion 0)                 
            
    IF OBJECT_ID('tempdb..#tblUsers') IS NOT NULL                  
   BEGIN                  
    DROP TABLE #tblUsers                  
   END               
            
   CREATE TABLE #tblUsers (UserID int,                   
   ParentUserID int                  
   )                  
   DECLARE @tblUser TABLE                  
   (UserID int,                   
   ParentUserID int                  
   )                  
   ;WITH Selects AS (                  
                       
     SELECT d.userID,d.ParentUserID as ParentUserID                  
     FROM    UserReportAuthority d  WITH(NOLOCK)                
     WHERE   d.UserID in (SELECT UserID FROM #Users)                  
     UNION ALL                  
     SELECT  t.UserID,  t.ParentUserID                   
     FROM    UserReportAuthority t WITH(NOLOCK)             
   INNER JOIN Selects s ON t.ParentUserID = s.userID                  
                  
   )                  
   INSERT INTO #tblUsers(UserID,ParentUserID)                  
   SELECT  UserID,ISNULL(ParentUserID,UserID)                  
   FROM Selects                    
                       
                     
   ; with zz as (Select t.UserID,t.ParentUserID from #tblUsers t             
   INNER JOIN UserMaster Um WITH(NOLOCK) ON UM.Userid  = t.UserID Where Um.IsActive = 1                  
   UNION                  
   Select t.UserID,t.ParentUserID from #tblUsers t             
   INNER JOIN UserActiveTo Um WITH(NOLOCK) ON UM.Userid  = t.UserID                   
   Where @Active = 0 --AND Um.UserActiveToDate between @StartDate and @EndDate                  
   )                   
   INSERT INTO @tblUser(UserID,ParentUserID)            
   SElect  Userid, ParentUserId from zz;            
            
        CREATE TABLE #CombinedData (                
            UserID INT,              
            UserName VARCHAR(250) ,            
   EmailSubject VARCHAR(1000),        
            RequestedInput VARCHAR(MAX),                
            RequestTimestamp DATETIME,                
            ResponseTimestamp DATETIME,                
            RequirementID INT,                  
            RequirementCode VARCHAR(50),                
            CandidateID INT,                 
            CandidateName VARCHAR(250)  ,            
            CandidateEmail VARCHAR(250) ,        
   EmailToCandidateID INT,        
   EmailReceiveFromSvcID INT        
        );                
              
        -- Populate the temporary table                
        INSERT INTO #CombinedData                
           SELECT         
    UM.UserID,             
    UM.DisplayUserName AS UserName,           
 ETC.EmailSubject as EmailSubject,        
    COALESCE(JSON_VALUE(ATL.RequestContent, '$.context'), ATL.RequestContent) AS RequestedInput,          
    MIN(ATL.RequestTimestamp) AS RequestTimestamp,            
    MAX(ATL.ResponseTimestamp) AS ResponseTimestamp, -- Example aggregation        
    RM.RequirementID,            
    RM.RequirementCode,            
 CM.CandidateID,            
    isnull(CM.FirstName, '') + ' ' + isnull(CM.LastName, '') AS CandidateName,            
    CM.Email AS CandidateEmail,        
 max(ETC.EmailToCandidateID)EmailToCandidateID,    
 ATL.EmailReceiveFromSvcID        
FROM APITransactionLog ATL WITH (NOLOCK)           
LEFT JOIN USERMaster UM WITH (NOLOCK)  ON UM.UserID = ATL.UserID              
LEFT JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON ERM.EmailReceiveFromSvcID = ATL.EmailReceiveFromSvcID         
LEFT JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID           
LEFT JOIN EmailToCandidateTxn ETX WITH (NOLOCK) ON ESR.EmailToCandidateTxnID = ETX.EmailToCandidateTxnID           
LEFT JOIN EmailToCandidate ETC WITH (NOLOCK) ON ETX.EmailToCandidateID = ETC.EmailToCandidateID           
LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON ETX.CandidateID = CM.CandidateID                    
LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON ETC.RequirementID = RM.RequirementID        
WHERE CAST(ATL.RequestTimestamp AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)                     
           AND  EXISTS (Select 1  from #tblUsers t where t.Userid  = UM.Userid )   
            
GROUP BY         
    UM.UserID, UM.DisplayUserName, RM.RequirementID, RM.RequirementCode, CM.CandidateID,         
 CM.FirstName, CM.Email,CM.LastName, ATL.RequestContent,ETC.EmailSubject,        
 ATL.EmailReceiveFromSvcID;          
                  
          
        IF (@IsExport = 1)                
        BEGIN                
            SELECT *,Count(1) Over() TotalCount                
            FROM #CombinedData                
            ORDER BY RequestTimestamp DESC;                
        END                
        ELSE                
        BEGIN                
            SELECT *,Count(1) Over() TotalCount                
            FROM #CombinedData                
            ORDER BY RequestTimestamp DESC                
            OFFSET (@PageNo - 1) * @PageSize ROWS                
            FETCH NEXT @PageSize ROWS ONLY;                
        END                
              
        DROP TABLE #CombinedData;                
              
        SET NOCOUNT OFF;                
    END TRY                
    BEGIN CATCH                
       EXEC dbo.uspErrorHandling;                
    END CATCH;                
END

GO

