CREATE PROCEDURE [dbo].[Beta_Usp_Bulk_Import_Profile_Report_V2]                        
-- =============================================                        
-- Author      : Sunil Jadhav                        
-- Create date : 04-12-2024                        
-- Description : Beta_Usp_Bulk_Import_Profile_Report              
-- ==============================================                
/*        
Change History               
Sr.No   Name            Date          Change                                         Reason               
1       Sunil Jadhav    27-Mar-2025   Added code to extract all rows                  Wrong result set avoiding duplicates                 
2       Sunil Jadhav    09-Apr-2025   Added Switch company Logic                      TA Team request (Ravish)              
3       Sunil Jadhav    23-Apr-2025   Removed CreatedDate from rowNum distinction     Duplication Error (Dhara sir)               
4       Sunil Jadhav    08-May-2025   Increased StatusMessage VARCHAR(250) → NVARCHAR(4000)             
5       Sunil Jadhav    16-May-2025   Added IsActive condition in user select           
6       Srishti Gaur    06-May-2025   Changed  @UserIDs varchar(500) → MAX          
7       Sandip Patel    12-Aug-2025   Optimized Queries for performance.        
8       Srishti Gaur    28-Aug-2025   Optimized temp tables, indexes, and unified export/paging     
9       Ravisha			11-Dec-2025   added check to not show RW candidates    
*/         
 @StartDate  DATETIME     = NULL, -- '2025-05-26',                          
    @EndDate    DATETIME     = NULL, -- '2025-05-27',                          
    @PageNo     INT          = 1,                          
    @PageSize   INT          = 20,                        
    @Active     BIT          = 0,                       
    @LogInUserID INT         = 0,                        
    @UserIDs    varchar(MAX) = NULL, --'1586',                        
    @IsExport   BIT          = 0  ,                
    @CompanyID  INT          = 1        
AS                        
BEGIN                        
    BEGIN TRY                        
        SET NOCOUNT ON;                        
     
	DECLARE @RWPermissionID INT = (SELECT CAST(Keyvalue as INT) FROM Appconfig WITH(NOLOCK) WHERE keytext ='RangamWorks-Groups')

    ------------------------------------------------------------------      
    -- Build Users temp table      
    ------------------------------------------------------------------      
    IF OBJECT_ID('tempdb..#Users') IS NOT NULL DROP TABLE #Users;                          
    CREATE TABLE #Users(UserID INT NOT NULL);                          
      
    IF @UserIDs IS NULL OR @UserIDs = ''            
       INSERT INTO #Users(UserID)                          
       SELECT DATA       
       FROM [dbo].[Split](ISNULL(@UserIDs,'') + ','+CAST(@LogInUserID AS VARCHAR(100)),',')                          
       OPTION(MAXRECURSION 0);                         
    ELSE            
       INSERT INTO #Users(UserID)                          
       SELECT DATA FROM [dbo].[Split](ISNULL(@UserIDs,''), ',')                          
       OPTION(MAXRECURSION 0);              
      
    CREATE CLUSTERED INDEX IX_Users_UserID ON #Users(UserID);                
      
    ------------------------------------------------------------------      
    -- Build hierarchy of users      
    ------------------------------------------------------------------      
    IF OBJECT_ID('tempdb..#tblUsers') IS NOT NULL DROP TABLE #tblUsers;                       
    CREATE TABLE #tblUsers (UserID INT NOT NULL, ParentUserID INT NOT NULL);                          
      
    ;WITH Selects AS (                          
        SELECT d.UserID,d.ParentUserID                          
        FROM UserReportAuthority d WITH(NOLOCK)               
        INNER JOIN UserMaster UM WITH(NOLOCK) ON d.UserID = UM.UserID             
        WHERE d.UserID IN (SELECT UserID FROM #Users)             
      
        UNION ALL                          
        SELECT t.UserID, t.ParentUserID                           
        FROM UserReportAuthority t WITH(NOLOCK)             
        INNER JOIN UserMaster UM WITH(NOLOCK) ON t.UserID = UM.UserID             
        INNER JOIN Selects s ON t.ParentUserID = s.UserID              
    )             
    INSERT INTO #tblUsers(UserID,ParentUserID)                          
    SELECT  s.UserID, ISNULL(s.ParentUserID,s.UserID)             
    FROM Selects s            
    INNER JOIN UserMaster UM WITH(NOLOCK) ON s.UserID = UM.UserID             
    WHERE ((@Active = 1 AND UM.IsActive = 1) OR (@Active = 0 AND 1=1));             
      
    CREATE CLUSTERED INDEX IX_tblUsers_UserID ON #tblUsers(UserID);                
      
    ------------------------------------------------------------------      
    -- Combined candidate data      
    ------------------------------------------------------------------      
    IF OBJECT_ID('tempdb..#CombinedData') IS NOT NULL DROP TABLE #CombinedData;                          
    CREATE TABLE #CombinedData (                        
        CandidateID NVARCHAR(100),                      
        CandidateName VARCHAR(MAX),                        
        FileName NVARCHAR(MAX),                        
        Email NVARCHAR(MAX),                        
        [Source] NVARCHAR(50),                        
        BucketFileID NVARCHAR(100),                        
        UploadedDate DATETIME,                        
        CreatedDate DATETIME,                         
        PortalName VARCHAR(MAX),                    
        StatusMessage NVARCHAR(4000),                    
        FileStatus VARCHAR(250),              
        CompanyID INT              
    );                        
      
    ------------------------------------------------------------------      
    -- Populate from ATS      
    ------------------------------------------------------------------      
    INSERT INTO #CombinedData                        
    SELECT                       
        TRY_CAST(CandidateID AS NVARCHAR(100)),                     
        CandidateName,                    
        FileName,                      
        Email,                      
        [Source],                      
        TRY_CAST(BucketFileID AS NVARCHAR(100)),                      
        UploadedDate,                      
        CreatedDate,                    
        PortalName,                    
        [Message],                    
        FileStatus,              
        CompanyID              
    FROM (                      
        SELECT                      
            TRY_CAST(BIFP.CandidateID AS NVARCHAR(100)) AS CandidateID,                      
            CM.CandidateName,                    
            BIFP.FilePath AS FileName,                      
            UM.UserEmail AS Email,                      
            'TalentArbor ATS' AS [Source],                        
            TRY_CAST(BIFP.BucketFileID AS NVARCHAR(100)) AS BucketFileID,                      
            BUPRT.CreatedDate AS UploadedDate,                      
            BIFP.[DateTime ] AS CreatedDate,                    
            PNM.PortalnameText AS PortalName,                    
            BIFP.[Message],                    
            BIFP.FileStatus,              
            BUPRT.CompanyID              
        FROM BulkImportFileProcessing BIFP WITH (NOLOCK)                      
        LEFT JOIN vw_CandidateBasicSearch CM WITH (NOLOCK) ON BIFP.CandidateID = Cm.CandidateID                    
        LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON Cm.CandidateID = CP.CandidateID                     
        LEFT JOIN PortalNameMaster PNM WITH (NOLOCK) ON CP.PortalNameID = PNM.PortalNameID                    
        LEFT JOIN BulkUploadProfileEtagTxn BUPRT WITH (NOLOCK) ON BIFP.BucketFileID = BUPRT.ETagId                      
        LEFT JOIN UserMaster UM WITH (NOLOCK) ON BUPRT.UserID = UM.UserID                      
        WHERE CAST(BUPRT.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate                       
          AND EXISTS (SELECT 1 FROM #tblUsers t WHERE t.Userid = UM.Userid)                
          AND CAST(BIFP.[DateTime ] AS DATE) = CAST(BUPRT.CreatedDate AS DATE)              
    ) CTE                 
    WHERE CreatedDate > UploadedDate;                    
      
    ------------------------------------------------------------------      
    -- Populate from Outlook      
    ------------------------------------------------------------------      
    INSERT INTO #CombinedData      
    SELECT       
        CandidateID, CandidateName, FileName, Email, [Source],       
        BucketFileID, UploadedDate, CreatedDate, PortalName,       
        Message, FileStatus, CompanyID              
    FROM (                    
        SELECT                      
            TRY_CAST(BIFP.CandidateID AS NVARCHAR(100)) AS CandidateID,                      
            CM.CandidateName,                    
            EA.AttachmentName AS FileName,                      
            ERM.EmailFrom AS Email,                      
            'Outlook' AS [Source],                      
            TRY_CAST(BIFP.BucketFileID AS NVARCHAR(100)) AS BucketFileID,                      
            ERM.EmailReceiveDate AS UploadedDate,                     
            BIFP.[DateTime ] AS CreatedDate,                    
            ERM.EmailSubject AS PortalName,                    
            BIFP.Message,                    
            BIFP.FileStatus,              
            ERM.CompanyID              
        FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)                      
        LEFT JOIN EmailReceiveFromSvcAttachment EA WITH (NOLOCK) ON EA.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID                      
        LEFT JOIN CreatedProfilesTxn CT WITH (NOLOCK) ON CT.EmailReceiveFromSVCAttachmentID = EA.EmailReceiveFromSVCAttachmentID                      
        LEFT JOIN BulkImportFileProcessing BIFP WITH (NOLOCK) ON CT.BucketFileID = BIFP.BucketFileID                      
        LEFT JOIN vw_CandidateBasicSearch CM WITH (NOLOCK) ON BIFP.CandidateID = Cm.CandidateID                            
        LEFT JOIN UserMaster UM WITH (NOLOCK) ON ERM.EmailFrom = UM.UserEmail                      
        WHERE CAST(CT.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate                             
          AND EXISTS (SELECT 1 FROM #tblUsers t WHERE t.Userid = UM.Userid)                     
          AND CAST(BIFP.[DateTime ] AS DATE) = CAST(ERM.EmailReceiveDate AS DATE)              
    ) A               
    WHERE CreatedDate > UploadedDate;              
      
    CREATE NONCLUSTERED INDEX IX_CombinedData_Filter       
        ON #CombinedData(CompanyID, CandidateID);        
      
           
    ;WITH CTEX AS      
(      
    SELECT               
        CandidateID, CandidateName, FileName, Email, [Source],       
        BucketFileID, UploadedDate, CreatedDate, PortalName,       
        StatusMessage, FileStatus, CompanyID,              
        ROW_NUMBER() OVER (      
            PARTITION BY CandidateID, CandidateName, FileName, Email, [Source],       
                         BucketFileID, UploadedDate, PortalName, StatusMessage, FileStatus      
            ORDER BY CandidateID DESC      
        ) AS RN              
    FROM #CombinedData             
)           
, Dedup AS      
(      
    SELECT *       
    FROM CTEX       
    WHERE RN = 1 AND CompanyID = @CompanyID      
)      
-- =========================================================      
-- Final Output (optimized, no BEGIN after CTE issue)      
-- =========================================================      
SELECT       
    d.CandidateID, d.CandidateName, d.FileName, d.Email, d.[Source],       
    d.BucketFileID, d.UploadedDate, d.CreatedDate, d.PortalName,       
    d.StatusMessage, d.FileStatus, d.CompanyID,      
    t.TotalCount      
FROM Dedup d      
CROSS JOIN (SELECT COUNT(*) AS TotalCount FROM Dedup) t      
LEFT JOIN  CandidateRangamworksTxn CRT with(nolock) ON CRT.CandidateID = d.CandidateID    
WHERE (@IsExport = 1 OR d.CandidateID IS NOT NULL) -- dummy WHERE to allow branching      
AND ( d.CandidateID NOT IN (SELECT CandidateID FROM CandidateRangamworksTxn crt WITH(NOLOCK)) AND
 @LogInUserID NOT IN ( select USERID  from userPermission where permissionid = @RWPermissionID)
) 
ORDER BY d.CandidateID DESC      
OFFSET (CASE WHEN @IsExport = 1 THEN 0 ELSE (@PageNo-1)*@PageSize END) ROWS      
FETCH NEXT (CASE WHEN @IsExport = 1 THEN 2147483647 ELSE @PageSize END) ROWS ONLY;      
      
DROP TABLE #CombinedData;      
                      
    SET NOCOUNT OFF;                        
    END TRY                        
    BEGIN CATCH                      
        EXEC dbo.uspErrorHandling;                        
    END CATCH;                        
END

GO

