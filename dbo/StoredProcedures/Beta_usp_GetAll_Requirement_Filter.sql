            
      
CREATE PROCEDURE [dbo].[Beta_usp_GetAll_Requirement_Filter]                                
--=============================================                                
--Author  : Haresh Kyada                                
--Create date : 04-11-2015                                
--Description : Search Requirements                                
--Parameters : Default parameters are Only Open Requirement means  status = 1 and Order by Job Title with Asc Order.                                
-- Modifed By : Sweta Rana                                 
--Modified  Date : 15-10-2019                                
-- Search By SDMID                                 
                                
--Updated ON  - 23/7/2020 - Sweta Rana                                
--LEFT JOIN JobtypeMaster -- Bill rate payrate replaced by salary when jobtype is permanent                                
                                
                                
--Modified By Sweta Rana -- 21-12-2020                                
-- Search By Rangam Category(earlier names as Category) And Client Category                                
                                
--Modifies By Sweta Rana -- 22-12-2020                                
--Search Director Service Delivery                                
                                
--Modified By Sweta Rana - 29-12-2020                                
-- Search By ZipCodeID                                
                                
--Modified By sweta rana                                
-- Added RangamWebsiteUrl to select -- CAB 9181 - request from karl             
        
--Modified By Hrishikesh Nangare - 17-09-2025                                
-- Added @HighBillRate parameter -- CAB 12099 - for filter BillRateFromClient above $80.        
                                
--Update History :-                                
------------------------------------------------------------------------------------------------------                                
--SrNo.     UpdatedDate                 UpdatedBy           Description                                
--1         31-Aug-2023     Kruti tur   Added Requirement status multiselect                                
--2         04-Sept-2023    Kruti tur   Added IsPriorityHigh                                    
--3         05-Oct-2023     Shailesh Desai  Change Rangam WebSite URL                                
--4   22-Jan-2024     Shailesh Desai  Added CountyrName in select list CAB ID : 8890                                
--5   15-May-2024     Srishti Gaur  Added a checkbox ZeroSubmissionRequirement  CABID:10439                     
--6   20-June-2024    Ravisha Joshi  Added parameters for JobType,ClientHiringManagerId,DepartmentId for TA                     
--7   09-NOV-2024     Haresh Kyada  Remove the @AccountTypeID field from the WHERE condition, as the Talon account is no longer used, and this flag is no longer needed.                   
--8. 20-May-2025   Brijesh      CAB 11566        
--9     | Haresh Kyada| 30-NOV-2025  | RangamWorks Group policy apply for role            
--10  10th DEC 2025   Drashti Patel CAB ID: 12099 for IsHighThreshold field        
--11  16-Dec-2025    Aravindhan.R  CAB ID: 12326 StateWise search and added IsReqSharedWithHireNYC for highligting req shared with HireNYC      
--12  08-Jan-2025    Aravindhan. R  CABID: 12364 SDM Name to be included in export
/*                                
                                
EXEC [dbo].[Beta_usp_GetAll_Requirement_Filter]                                
@PageNo                   = 1,                                
@PageSize                 = 20,                                
@IsAllRequirement         = 1,                                
@SearchString             = '""',                                
@ClientID                 = NULL,                                
@VMSManagerID             = NULL,                                
@StatusID                 = 1,                                
@StartDate                = NULL,              
@EndDate                  = NULL,                                
@StateID                  = NULL,                              
@UserID                   = 12476,                                
@AccountTypeID            = 1,                                
@RoleID                   = 8,                                
@AccountManagerID         = NULL,                                
@TeamLeadID               = NULL,                                
@RecruiterID              = NULL,                          @OnlyPipelineRequirement  = 0,                                
@PipelineStatusID         = NULL,                                
@IsRAR                    = 0,                                
@IsVetsRequirement        = 0,                                
@IsJobPostOnZipRecruiter  = 0,                                
@OrderBy                  = 'RequirementID',                                
@SortBy                   = 'DESC',                                
@CompanyID                = 1,                                
@SDMID       = null,                                
@ClientIDs      = NULL                                
,@FromAdminHeader    = 0,               
@IsJobRemote     = 0,                                
@RangamCategoryIDs    = NULL,                                 
@ClientCategory     = NULL,                         
@DSDID       = null,                                
@ZipCodeID      = NULL                                  
,@Miles       = NULL                                
,@CountryID      = null                
                
DECLARE                
  */                                
                                
@PageNo      INT    = 1                                
,@PageSize     INT    = 20                                
,@IsAllRequirement   BIT    = NULL                                
,@SearchString    VARCHAR(1500) = '""'                                
,@ClientID     INT    = NULL                                
,@VMSManagerID    INT    = NULL                                
,@StatusID     INT    = 1                                
,@StartDate     DATETIME  = NULL                                
,@EndDate     DATETIME  = NULL                             
,@StateID     INT    = NULL          
,@CityID     INT    = NULL       
,@UserID     INT    = 0                                
,@AccountTypeID    INT    = NULL                            
,@RoleID     INT    = 0                                
,@AccountManagerID   INT    = NULL                                
,@TeamLeadID    INT    = NULL                                
,@RecruiterID    INT    = NULL                                
,@OnlyPipelineRequirement BIT    = 0                                
,@PipelineStatusID   BIT    = NULL                                
,@IsRAR      BIT    = 0                                
,@IsVetsRequirement   BIT    = 0                                
,@IsJobPostOnZipRecruiter BIT    = 0                                
,@OrderBy     VARCHAR(50)  = 'RequirementID'                                
,@SortBy     VARCHAR(5)  = 'DESC'                                
,@CompanyID     TINYINT   = 1                                
,@SDMID      INT    = null                                
,@ClientIDs     VARCHAR(2000) = NULL                                
,@FromAdminHeader   BIT    = 0                                
,@IsJobRemote    BIT    = 0                                
,@RangamCategoryIDs   VARCHAR(2000)   = NULL                            
,@ClientCategory   VARCHAR(2000)   = NULL                              
,@DSDID      INT    = 0                                
,@ZipCodeID     INT    = 0                               
,@Miles      INT    = 0                                
,@CountryID     INT    = 0                                
,@StatusIDs     VARCHAR(2000) = NULL                                
,@IsPriorityHigh   BIT    = 0                               
,@ZeroSubmissionRequirement BIT    = 0                       
,@DepartmentID    INT    = 0              
,@ClientHiringManagerID  INT    = 0                    
,@JobTypeIDs    NVARCHAR(100) = NULL          
,@HighBillRate              BIT             =   0        
                              
AS                                
BEGIN                 
    BEGIN TRY                                
        SET NOCOUNT ON;                                
                       
              
  DECLARe @IsRangamCares bit=0        
   DECLARE @PermissionID INT,@CheckPermissionID INT=0          
   SELECT @CheckPermissionID=KeyValue                
  FROM AppConfig WITH (NOLOCK)                
  WHERE KeyText = 'RangamWorks-Groups';          
        
  --Declare @HireNYCPortalNameID INT = 0;      
  --SELECT @HireNYCPortalNameID      
  --FROM AppConfig WITH (NOLOCK)                
  --WHERE KeyText = 'PortalName.HireNYC';      
      
   SELECT @PermissionID = PermissionID                
    FROM UserPermission WITH (NOLOCK)                
    WHERE UserID = @UserID                
      AND PermissionID = @CheckPermissionID          
    SET @PermissionID = ISNULL(@PermissionID, 0);               
                 
              
   DECLARE @IsUserRole23 BIT = CASE WHEN @RoleID = 23 THEN 1 ELSE 0 END;              
   DECLARE @IsNotRangamCares BIT = CASE WHEN @IsRangamCares = 0 THEN 1 ELSE 0 END;              
              
   DECLARE @ExcludeFolderIds TABLE (ID INT);              
                
              
    -- Set folder exclusion based on logic              
    DECLARE @ExcludeFolderIdsList VARCHAR(MAX);              
    IF @IsRangamCares = 0 AND @RoleID != 23              
     INSERT INTO @ExcludeFolderIds(ID)              
     VALUES (21), (52);              
    ELSE              
     INSERT INTO @ExcludeFolderIds(ID)              
     VALUES (21);            
           
        
        DECLARE @RangamCareerURL varchar(250)=NULL;                                
        SET @RangamCareerURL=( Select Keyvalue from appconfig where KeyText='RangamCareer.IndexingAPI.SiteURL' and CompanyID=@CompanyID)+'jobs/jobdetails/';                                
        DECLARE @FirstRec INT, @SCNT INT= 1; --, @IsVetsRequirementUser bit = 0                                    
        SELECT @FirstRec = (@PageNo - 1) * @PageSize;                                
                                     
        IF OBJECT_ID('tempdb..#BasicSearchRequirement')IS NOT NULL                                
  BEGIN                                
      DROP TABLE #BasicSearchRequirement;                                
  END                                
  IF OBJECT_ID('tempdb..#BasicSearchRequirementID')IS NOT NULL                                
  BEGIN                                
      DROP TABLE #BasicSearchRequirementID;                                
  END                                
  IF OBJECT_ID('tempdb..#TempRequirementIDs')IS NOT NULL                                
  BEGIN                                
      DROP TABLE #TempRequirementIDs;                 
  END                                
                                
        CREATE TABLE #BasicSearchRequirement(RequirementID INT );                                
        CREATE TABLE #BasicSearchRequirementID(RequirementID INT primary key);                                
        CREATE TABLE #TempRequirementIDs(RequirementID INT , ID INT Identity(1,1) primary key, Cnt int);                                
                                 
  DECLARE @Inhouse INT =0                                
  DECLARE @InHouseClientID INT=110                                
  SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)                                 
  inner join UserPermission UM WITH(NOLOCK)                                
   ON UM.PermissionID=P.PermissionID                                 
  WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@UserID                                
  --set @StatusID=null                      
                                     
        IF @StartDate IS NULL OR @StartDate = ''                                
        BEGIN                                
            -- SET @StartDate = DATEADD(Year, -10, GETDATE()); ------   Sandip Patel -- Commented on 3 nov 2022                                
            SET @StartDate = DATEADD(Year, -5, GETDATE());                                  
        END;                       
          
        IF @EndDate IS NULL OR @EndDate = ''                                
        BEGIN                                
            SET @EndDate = GETDATE();                                
        END;                                               
                                
        IF @CountryID is null                                 
        BEGIN                                
            SET @CountryID  = 0                          
        END                       
                                
        SET @EndDate=DATEADD(ms, 86399997,@EndDate)                                
                                
        IF @FromAdminHeader=1                                 
        BEGIN                                
            --PRINT 'role admin';                                
            INSERT INTO #BasicSearchRequirementID                                
            SELECT DISTINCT                                
                RM.RequirementID                                
            FROM RequirementMaster RM WITH (NOLOCK)                                
            WHERE RM.CompanyID = @CompanyID                                
            AND ((@Inhouse>0 AND 1=1) OR (@Inhouse=0 AND RM.ClientID<>@InHouseClientID))                                
            AND ((@CountryID > 0 and (RM.CountryID = @CountryID        
   OR EXISTS (        
     SELECT 1        
     FROM vw_RequirementLocation RL WITH (NOLOCK)        
     WHERE RL.RequirementID = RM.RequirementID        
      AND RL.CountryID = @CountryID        
   ))        
   ) OR (@CountryID = 0 and 1 = 1))                                
            --      AND NOT EXISTS                                
            --(                                
            --    SELECT 1                                
            --    FROM RequirementPipelinetxn WITH (NOLOCK)                                
            --    WHERE PipeLinedRequirementID = RM.RequirementID                                
            --);                                
        END                                
        ELSE IF @OnlyPipelineRequirement > 0                                
        BEGIN                               
            -- PRINT '@OnlyPipelineRequirement';                                
            IF @IsAllRequirement = 0 --if @all is 0 then search in only user assign else search in all requirement                                
            BEGIN                                
                INSERT INTO #BasicSearchRequirementID                            
                SELECT DISTINCT                                
                        RM.RequirementID                                
                FROM RequirementMaster RM WITH (NOLOCK)                                
                        INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID                          
                                                                            AND RUT.IsRequirementAssignedActive = 1                                
                        INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID                                
                        INNER JOIN                                
                (                                
                    SELECT ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) RN,                                
                            PipeLinedRequirementID,                                
                            IsActive   
                    FROM RequirementPipelineTxn WITH (NOLOCK)                                
                ) X ON X.RN = 1                                
                        AND X.PipeLinedRequirementID = RM.RequirementID                                
                WHERE RM.CompanyID = @CompanyID                                
                AND ((@CountryID > 0 and (RM.CountryID = @CountryID        
    OR EXISTS (        
      SELECT 1        
      FROM vw_RequirementLocation RL WITH (NOLOCK)        
      WHERE RL.RequirementID = RM.RequirementID        
        AND RL.CountryID = @CountryID        
    ))) OR (@CountryID = 0 and 1 = 1))                                
                                          AND RUT.UserID = @UserID        
                                                  
                ----AND CM.ClientAccountTypeID = @AccountTypeID                                
                AND (((@PipelineStatusID IS NOT NULL                                
                                                 AND @PipelineStatusID = 1)                                
                                                AND X.IsActive = 1)                                
                                               OR ((@PipelineStatusID IS NOT NULL                                
                                                    AND @PipelineStatusID = 0)                                
                                                   AND X.IsActive = 0)                                
        OR ((@PipelineStatusID IS NULL)                                
                                                   AND 1 = 1))                                
           AND ((@Inhouse>0 AND 1=1)                                
           OR( @Inhouse=0 AND                                 
           (RM.ClientID<>@InHouseClientID                                
           OR (RM.RequirementID IN (                                
           (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)                                
             union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID                                
             union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID
			 )                                
           ))));                                
                         END;                                
                     ELSE                                
                         BEGIN                                
       IF(@RoleID IN(10, 14, 8))  --Search Associate,Team Lead,Recruiter              
                                 BEGIN                                
                                     INSERT INTO #BasicSearchRequirementID                                
                                            SELECT DISTINCT                                
                                                   RM.RequirementID                                
                                            FROM RequirementMaster RM WITH (NOLOCK)                                
            INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID                                
                                                 INNER JOIN                                
                                            (                                
                                                SELECT ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) RN,                                
                                                       PipeLinedRequirementID,                                
              IsActive                                
                                                FROM RequirementPipelineTxn WITH (NOLOCK)                               
                                            ) X ON X.RN = 1                                
                                                   AND X.PipeLinedRequirementID = RM.RequirementID                                
                                            WHERE RM.CompanyID = @CompanyID                                
       AND ((@CountryID > 0 and (RM.CountryID = @CountryID        
    OR EXISTS (        
      SELECT 1        
      FROM vw_RequirementLocation RL WITH (NOLOCK)        
      WHERE RL.RequirementID = RM.RequirementID        
        AND RL.CountryID = @CountryID        
    ))) OR (@CountryID = 0 and 1 = 1))                                
              AND ((@Inhouse>0 AND 1=1) OR (@Inhouse=0 AND RM.ClientID<>@InHouseClientID))                                
                                                  ----AND CM.ClientAccountTypeID = @AccountTypeID                                
                                                  AND (((@PipelineStatusID IS NOT NULL                                
                           AND @PipelineStatusID = 1)                                
                                                        AND X.IsActive = 1)                      
                                                       OR ((@PipelineStatusID IS NOT NULL                                
                                                            AND @PipelineStatusID = 0)                                
                                                           AND X.IsActive = 0)                                
                                                       OR ((@PipelineStatusID IS NULL)                                
                          AND 1 = 1))                                
             AND ((@Inhouse>0 AND 1=1)                                
             OR( @Inhouse=0 AND                                 
             (RM.ClientID<>@InHouseClientID                                
             OR (RM.RequirementID IN (                                
             (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)                                
               union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID                                
               union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)                                
             ))))                                
           union                                 
            SELECT DISTINCT                                
                RM.RequirementID                                
            FROM RequirementMaster RM WITH (NOLOCK)                                
              INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID                                
                            AND RUT.IsRequirementAssignedActive = 1                                
              INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID                           
              INNER JOIN                                
  (                                
             SELECT ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) RN,                                
                 PipeLinedRequirementID,                                
                 IsActive                                
             FROM RequirementPipelineTxn WITH (NOLOCK)                                
            ) X ON X.RN = 1                                
                AND X.PipeLinedRequirementID = RM.RequirementID                                
           WHERE RM.CompanyID = @CompanyID                                
            AND ((@CountryID > 0 and (RM.CountryID = @CountryID        
  OR EXISTS (        
      SELECT 1        
      FROM vw_RequirementLocation RL WITH (NOLOCK)        
      WHERE RL.RequirementID = RM.RequirementID        
        AND RL.CountryID = @CountryID        
    ))) OR (@CountryID = 0 and 1 = 1))                                
            AND RUT.UserID = @UserID                                 
            AND RM.ClientID=@InHouseClientID                                
            ----AND CM.ClientAccountTypeID = @AccountTypeID                                
            AND (((@PipelineStatusID IS NOT NULL                                
                                                AND @PipelineStatusID = 1)                                
          AND X.IsActive = 1)                                
            OR ((@PipelineStatusID IS NOT NULL                                
                                                    AND @PipelineStatusID = 0)                                
  AND X.IsActive = 0)                                
            OR ((@PipelineStatusID IS NULL)                                
                                                   AND 1 = 1))                                
              AND ((@Inhouse>0 AND 1=1)                                
           OR( @Inhouse=0 AND                                 
           (RM.ClientID<>@InHouseClientID                                
           OR (RM.RequirementID IN (          
           (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)                                
             union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID                                
             union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)                                
           ))));                                
                                 END;                                
                 ELSE                                
                                 BEGIN                                
                                     INSERT INTO #BasicSearchRequirementID                                
                                            SELECT DISTINCT                                
                                                   RM.RequirementID                                
         FROM RequirementMaster RM WITH (NOLOCK)                                
                                                 INNER JOIN                                
                                            (                                
      SELECT ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) RN,                                
                                                       PipeLinedRequirementID,                                
                                                       IsActive,                                
                                                       CreatedDate                                
                                                FROM RequirementPipelineTxn WITH (NOLOCK)                                
                                            ) X ON X.RN = 1                                
                                                   AND X.PipeLinedRequirementID = RM.RequirementID                                
                                            WHERE RM.CompanyID = @CompanyID                                
              AND ((@CountryID > 0 and (RM.CountryID = @CountryID        
    OR EXISTS (        
      SELECT 1        
      FROM vw_RequirementLocation RL WITH (NOLOCK)        
      WHERE RL.RequirementID = RM.RequirementID        
        AND RL.CountryID = @CountryID        
    ))) OR (@CountryID = 0 and 1 = 1))                                
              AND ((@Inhouse>0 AND 1=1) OR (@Inhouse=0 AND RM.ClientID<>@InHouseClientID))                                
                                                  AND (((@PipelineStatusID IS NOT NULL                                
                                                         AND @PipelineStatusID = 1)                                
                                                        AND X.IsActive = 1)                                
                                                       OR ((@PipelineStatusID IS NOT NULL                                
                                                            AND @PipelineStatusID = 0)                                
           AND X.IsActive = 0)                                
                                               OR ((@PipelineStatusID IS NULL)                                
                     AND 1 = 1))                                
              AND ((@Inhouse>0 AND 1=1)                                
           OR( @Inhouse=0 AND                                 
           (RM.ClientID<>@InHouseClientID                                
           OR (RM.RequirementID IN (                                
           (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)                                
             union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID                                
             union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)                                
           ))))                                
           UNION                                 
            SELECT DISTINCT                                
                RM.RequirementID                                
            FROM RequirementMaster RM WITH (NOLOCK)                                
              INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID                                
                            AND RUT.IsRequirementAssignedActive = 1                            
              INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID                                
              INNER JOIN                                
            (                                
      SELECT ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) RN,                                
                 PipeLinedRequirementID,                                
                 IsActive                                
             FROM RequirementPipelineTxn WITH (NOLOCK)                                
            ) X ON X.RN = 1                                
                AND X.PipeLinedRequirementID = RM.RequirementID                                
 WHERE RM.CompanyID = @CompanyID                                
            AND ((@CountryID > 0 and (RM.CountryID = @CountryID        
    OR EXISTS (        
      SELECT 1        
      FROM vw_RequirementLocation RL WITH (NOLOCK)        
      WHERE RL.RequirementID = RM.RequirementID        
        AND RL.CountryID = @CountryID        
    ))) OR (@CountryID = 0 and 1 = 1))                                
            AND RUT.UserID = @UserID                                 
            AND RM.ClientID=@InHouseClientID                                
            ----AND CM.ClientAccountTypeID = @AccountTypeID                                
            AND (((@PipelineStatusID IS NOT NULL                                
                                                AND @PipelineStatusID = 1)                                
            AND X.IsActive = 1)                                
            OR ((@PipelineStatusID IS NOT NULL                                
                                                    AND @PipelineStatusID = 0)                                
                                                   AND X.IsActive = 0)                         
            OR ((@PipelineStatusID IS NULL)                                
                                                   AND 1 = 1))                                
           AND ((@Inhouse>0 AND 1=1)                                
           OR( @Inhouse=0 AND                                 
           (RM.ClientID<>@InHouseClientID                                
           OR (RM.RequirementID IN (                                
           (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)                                
             union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID                                
             union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)                                
           ))));                                
                                 END;                                
                         END;                                
                 END;                                
        ELSE                                
        BEGIN                                
        IF @IsAllRequirement = 0 --if @all is 0 then search in only user assign else search in all requirement                                
        BEGIN                                
                             INSERT INTO #BasicSearchRequirementID                                
                                    SELECT DISTINCT                                                                       RM.RequirementID                                
                                    FROM RequirementMaster RM WITH (NOLOCK)                                
                                         INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID                                
                                  AND RUT.IsRequirementAssignedActive = 1                                
                                         INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID                                
                                    WHERE RM.CompanyID = @CompanyID                                
            AND ((@CountryID > 0 and (RM.CountryID = @CountryID        
    OR EXISTS (        
      SELECT 1        
      FROM vw_RequirementLocation RL WITH (NOLOCK)        
      WHERE RL.RequirementID = RM.RequirementID        
        AND RL.CountryID = @CountryID        
    ))) OR (@CountryID = 0 and 1 = 1))                                
                                          AND RUT.UserID = @UserID                                
                                          ----AND CM.ClientAccountTypeID = @AccountTypeID                                
                      AND NOT EXISTS                                
                                    (                                
                                        SELECT 1                                
      FROM RequirementPipelinetxn WITH (NOLOCK)                                
                                        WHERE PipeLinedRequirementID = RM.RequirementID                                
                                    )                                
          AND ((@Inhouse>0 AND 1=1)                                
           OR( @Inhouse=0 AND                                 
           (RM.ClientID<>@InHouseClientID                                
           OR (RM.RequirementID IN (select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID                                
             union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)                                
           ))));                                
                         END;                                
        ELSE                                
        BEGIN                                
        IF(@RoleID IN(10, 14, 8))--Search Associate,Team Lead,Recruiter                                
        BEGIN                                
                                     INSERT INTO #BasicSearchRequirementID                                
                                            SELECT DISTINCT                                
                                                   RM.RequirementID                                
                                            FROM RequirementMaster RM WITH (NOLOCK)                                
                                                 INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID                              
                                            WHERE RM.CompanyID = @CompanyID                                
              AND ((@CountryID > 0 and (RM.CountryID = @CountryID        
    OR EXISTS (        
      SELECT 1        
      FROM vw_RequirementLocation RL WITH (NOLOCK)        
      WHERE RL.RequirementID = RM.RequirementID        
        AND RL.CountryID = @CountryID        
    ))) OR (@CountryID = 0 and 1 = 1))                                
              ----AND CM.ClientAccountTypeID = @AccountTypeID                                
                                                  AND NOT EXISTS                                
                                            (                                
                                                SELECT 1                                
                                                FROM RequirementPipelinetxn WITH (NOLOCK)                                
                                                WHERE PipeLinedRequirementID = RM.RequirementID                                
                                            )                                
           AND ((@Inhouse>0 AND 1=1)                                
           OR( @Inhouse=0 AND                                 
           (RM.ClientID<>@InHouseClientID                                
           OR (RM.RequirementID IN (                                
           (select RequirementID FROM RequirementAssignTxn a WITH (NOLOCK) Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)                                
             union select RequirementID FROM RequirementUserTxn a WITH (NOLOCK) Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID                                
             union select RequirementID FROM RequirementUserTxn a WITH (NOLOCK) Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)                                
           ))))                                  
            AND RM.CreatedDate between @StartDate and @EndDate -------------Sandip Patel added on 3 nov 2022                                
                                
           UNION                                  
            SELECT                                  
            RM.RequirementID                                
         FROM RequirementMaster RM WITH (NOLOCK)                                
             INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK)                                 
             ON RUT.RequirementID = RM.RequirementID AND RUT.IsRequirementAssignedActive = 1                                
             INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID                                
           WHERE RM.CompanyID = @CompanyID                                
            AND ((@CountryID > 0 and (RM.CountryID = @CountryID        
    OR EXISTS (        
      SELECT 1        
      FROM vw_RequirementLocation RL WITH (NOLOCK)        
      WHERE RL.RequirementID = RM.RequirementID        
        AND RL.CountryID = @CountryID        
    ))) OR (@CountryID = 0 and 1 = 1))                                
            AND RUT.UserID = @UserID AND RM.ClientID=@InHouseClientID                                
     ----AND CM.ClientAccountTypeID = @AccountTypeID                                
            AND ((@Inhouse>0 AND 1=1)                                
             OR( @Inhouse=0 AND                                 
             (RM.ClientID<>@InHouseClientID                                
             --OR (RM.RequirementID IN (                                
             -- select RequirementID FROM RequirementUserTxn a WITH (NOLOCK) Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID                                
             --  union select RequirementID FROM RequirementUserTxn a WITH (NOLOCK) Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)                                
             --)    ------------- Sandip patel Commented  on 03Nov2022                                
             OR (EXISTS(select 1 FROM RequirementUserTxn a WITH (NOLOCK)                                 
         Where a.RequirementID = RM.RequirementID and  @UserID  in (a.AccountManager, a.TeamLead )))   -------- SANDIP PATEL Add - marge two query into one. Added on 03Nov2022                                
                                
             )))                                
            AND RM.CreatedDate between @StartDate and @EndDate -------------Sandip Patel added  on 3 nov 2022                                
                                            
                                 END;                                
        ELSE                                
        BEGIN                                
                                --PRINT 'role admin';                                
                                     INSERT INTO #BasicSearchRequirementID                                
                                            SELECT DISTINCT                                
    RM.RequirementID                                
                                            FROM RequirementMaster RM WITH (NOLOCK)                                
                       WHERE RM.CompanyID = @CompanyID                                
           AND ((@CountryID > 0 and (RM.CountryID = @CountryID        
    OR EXISTS (        
      SELECT 1        
      FROM vw_RequirementLocation RL WITH (NOLOCK)        
      WHERE RL.RequirementID = RM.RequirementID        
        AND RL.CountryID = @CountryID        
    ))) OR (@CountryID = 0 and 1 = 1))                                
           AND NOT EXISTS                                
                                            (                                
                                                SELECT 1                                
                                            FROM RequirementPipelinetxn WITH (NOLOCK)                                
                                                WHERE PipeLinedRequirementID = RM.RequirementID                                
                                            )                                
           AND ((@Inhouse>0 AND 1=1)                                
             OR( @Inhouse=0 AND                                 
             (RM.ClientID<>@InHouseClientID                                
             OR (RM.RequirementID IN (                                
             (select RequirementID FROM RequirementAssignTxn a  WITH (NOLOCK) Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)                                
               union                                 
              select RequirementID FROM RequirementUserTxn a  WITH (NOLOCK) Where a.RequirementID = RM.RequirementID and @UserID in (a.AccountManager,  a.TeamLead,  a.SDMID))                     
             ))))                                
            AND RM.CreatedDate between @StartDate and @EndDate -------------Sandip Patel added  on 3 nov 2022                                
                                
          UNION                                  
            SELECT DISTINCT                                
            RM.RequirementID                                
           FROM RequirementMaster RM WITH (NOLOCK)                                
             INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK)                                 
             ON RUT.RequirementID = RM.RequirementID AND RUT.IsRequirementAssignedActive = 1                                
             INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID                                
           WHERE RM.CompanyID = @CompanyID                                
              AND ((@CountryID > 0 and (RM.CountryID = @CountryID        
    OR EXISTS (        
      SELECT 1        
      FROM vw_RequirementLocation RL WITH (NOLOCK)        
      WHERE RL.RequirementID = RM.RequirementID        
        AND RL.CountryID = @CountryID        
  ))) OR (@CountryID = 0 and 1 = 1))                                
              AND RUT.UserID = @UserID                                
      ----AND CM.ClientAccountTypeID = @AccountTypeID                                
              AND ((@Inhouse>0 AND 1=1)                                
             OR( @Inhouse=0 AND                                 
             (RM.ClientID<>@InHouseClientID                                
             OR ( EXISTS (                                
              select RequirementID FROM RequirementUserTxn a  WITH (NOLOCK) Where a.RequirementID = RM.RequirementID and @UserID in (a.AccountManager,  a.TeamLead,  a.SDMID)                                
              ) -------- SANDIP PATEL Add - marge two query into one. Added on 03Nov2022                                
             ))))                                
            AND RM.CreatedDate between @StartDate and @EndDate -------------Sandip Patel added  on 3 nov 2022                                
                                
                                 END;                                
        END;                                
        END;                       
                  
        INSERT INTO #BasicSearchRequirement                                
        SELECT *                                
        FROM #BasicSearchRequirementID;                                
        --CREATE NONCLUSTERED INDEX IX_BasicSearchRequirementID_RequirementID ON #BasicSearchRequirementID(RequirementID DESC);                                
                                  
        --==============Insert into Search Query log Table.==================================================                                
        DECLARE  @Req_SearchQueryLogId TABLE (Req_SearchQueryLogId INT)                                
                                
       INSERT INTO @Req_SearchQueryLogId(Req_SearchQueryLogId)                                 
       EXEC [dbo].[usp_IU_SearchQueryLog]                                 
        @SearchQueryLogId  = 0,                                
        @StoredProcName  = 'Beta_usp_GetAll_Requirement_Filter',                                
        @SearchString = @SearchString,                                
        @UserID = @UserID                                
                                    
                                      
        ------------Basic Search                                 
        IF(@SearchString IS NOT NULL                                
        AND @SearchString <> '' AND @SearchString <> '""')                                
        BEGIN                                
                     --PRINT 'Search string';                                
                                    
        --Select  @SearchString = dbo.udf_ProperStringforFullTextSearch(@SearchString) ---replace(replace(@SearchString,char(147),char(34)),char(148),char(34))                                
                                
                     INSERT INTO #BasicSearchRequirement WITH(TABLOCKX)                                
                            SELECT RM.RequirementID                                
                FROM RequirementSearchString RM WITH (NOLOCK)                                
                            WHERE RM.CompanyID = @CompanyID                                
                                  AND CONTAINS(SearchString, @SearchString)                                
                                  AND EXISTS                                
                            (                                
       SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                            )                                
                            UNION                                
                            SELECT RM.RequirementID                                
                            FROM RequirementMASter RM WITH (NOLOCK)                                
                            WHERE RM.CompanyID = @CompanyID                                
                                  AND CONTAINS((RequirementCode,                                
           RequirementJobDescription,                                
                                                ClientJobCode,                                
                                                ActualRequirement), @SearchString)                                
                                  AND EXISTS                                
                            (                                
                                SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                            )                                
                            UNION                                
                            SELECT RM.RequirementID                                
                            FROM RequirementMASter RM WITH (NOLOCK)                                
                                 INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID                                
    INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID                                
                                 INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID                                
                            WHERE RM.CompanyID = @CompanyID                       
                                  AND CONTAINS(ZipCode, @SearchString)                                
                                  AND EXISTS                                
                            (                                
    SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                            )                                
                            UNION                                
                            SELECT RM.RequirementID                                
                            FROM RequirementMASter RM WITH (NOLOCK)                                
                                 INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID                                
                                 INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID                                
                                 INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID                                
          INNER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID                                
                            WHERE RM.CompanyID = @CompanyID                                
                                  AND CONTAINS(CityName, @SearchString)                                
                                  AND EXISTS                                
                            (                                
                      SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                            )                                
                            UNION                                
                            SELECT RM.RequirementID                                
                            FROM RequirementMASter RM WITH (NOLOCK)                                
                                 INNER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID                                
 WHERE RM.CompanyID = @CompanyID                                
                                  AND CONTAINS(JobTitleText, @SearchString)                              
                                  AND EXISTS                                
                            (                                
                                SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                            )                                
                            UNION                                
                            SELECT RM.RequirementID                                
              FROM RequirementMASter RM WITH (NOLOCK)                                
                                 INNER JOIN ClientMaster CMst ON RM.ClientID = CMst.ClientID                                
                            WHERE RM.CompanyID = @CompanyID                                
                                  AND CONTAINS(ClientName, @SearchString)                                
                                  AND EXISTS                                
                            (                                
                                SELECT 1                   
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                            );                                
                     SET @SCNT = @SCNT + 1;                                
                 END;           
                         
        ------------ Filter Requirement Criterias...............                                
        -------State Wise Search----------------                                
        IF @StateID <> 0                               
        BEGIN                                
                   --  PRINT 'stateid';                                
                     INSERT INTO #BasicSearchRequirement                                
                            SELECT DISTINCT                                
                                   RM.RequirementID                                
                            FROM RequirementMaster RM WITH (NOLOCK)                                
                                 LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID                                
         LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID                                
                                 LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID                                
                                 LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID                                
                                 LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID                                
                            WHERE RM.CompanyID = @CompanyID                                
                                  AND SM.StateID = @StateID                                
                                  AND EXISTS                                
                            (                                
                                SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                  )                                
                            UNION                                
                            SELECT RM.RequirementID                                
                            FROM RequirementMaster RM WITH (NOLOCK)                                
LEFT OUTER JOIN RequirementOtherLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID                                
                LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID                                
                                 LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID                                
                                 LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID                                
                                 LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID                                
                            WHERE RM.CompanyID = @CompanyID                                
                                  AND SM.StateID = @StateID                                
                                  AND EXISTS                                
                            (                                
                                SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                            );                                
                     SET @SCNT = @SCNT + 1;                                
                 END;                                
        ------- city wise search that includes all zipcodes over that city---------------           
        
  -- City Wise Search      
IF @CityID <> 0      
BEGIN      
    INSERT INTO #BasicSearchRequirement      
    SELECT DISTINCT RM.RequirementID      
    FROM RequirementMaster RM WITH (NOLOCK)      
         LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID      
         LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID      
         LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID      
         LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID      
    WHERE RM.CompanyID = @CompanyID      
          AND CM.CityID = @CityID      
          AND EXISTS (SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID = RM.RequirementID)      
    UNION      
    SELECT RM.RequirementID      
    FROM RequirementMaster RM WITH (NOLOCK)      
         LEFT OUTER JOIN RequirementOtherLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID      
         LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID      
         LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID      
         LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID      
    WHERE RM.CompanyID = @CompanyID      
          AND CM.CityID = @CityID      
          AND EXISTS (SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID = RM.RequirementID);      
    SET @SCNT = @SCNT + 1;      
END;      
-------------------------------      
        --ZipCode Wise Search                                
        IF @ZipCodeID <> 0                                
        BEGIN                                
                                
     IF @Miles=0 OR @Miles is NULL                                
     BEGIN                                
      SET @Miles=5                                
     END                                
                                
     DECLARE @OLat FLOAT,@OLong FLOAT                                
     DECLARE @GEO1 GEOGRAPHY=NULL                                
     --Delete Temp if Exists                                
     IF OBJECT_ID('tempdb..#tmpZip') IS NOT NULL                                
      BEGIN                                
       DROP TABLE #tmpZip                                
      END                  
     SELECT @OLat=zm.Latitude                                
      ,@OLong=zm.Longitude                                 
     FROM ZIPCodeMaster ZM WITH (NOLOCK)                                 
     WHERE zm.ZIPCodeID=@ZipCodeID                  
                                     
                                
     --==================================================                                
     IF @OLat IS NOT NULL AND @OLong IS NOT NULL                                
      BEGIN                                
       SET @geo1= GEOGRAPHY::Point(@OLat, @OLong, 4326)                                     
      END                                 
                                
     ;with TmpMiles as (                                
      SELECT RL.RequirementID                                
       ,CASE WHEN @OLat IS NOT NULL THEN ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(ZCM.Latitude,0),ISNULL(ZCM.Longitude,0), 4326)))/ 1609.344, 2) ELSE 0 END  as Miles                                
       FROM RequirementLocation RL WITH (NOLOCK)                         
        INNER JOIN AddressMaster AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID                                
        INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID                                                                
       WHERE RL.CompanyID = @CompanyID                     
       AND EXISTS ( SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID = RL.RequirementID )                                
                 UNION                                
      SELECT RL.RequirementID                                
       ,CASE WHEN @OLat IS NOT NULL THEN ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(ZCM.Latitude,0),ISNULL(ZCM.Longitude,0), 4326)))/ 1609.344, 2) ELSE 0 END  as Miles                                      
                            FROM  RequirementOtherLocation RL WITH (NOLOCK)                                 
                                 INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID                                                            
         INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID                                                                
                            WHERE RL.CompanyID = @CompanyID                                                                  
                           AND EXISTS ( SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID = RL.RequirementID )                                
     )                                
                                
                   --  PRINT 'stateid';                                
                  INSERT INTO #BasicSearchRequirement                                
                            SELECT DISTINCT                  
                                   RM.RequirementID                                
                          FROM RequirementMaster RM WITH (NOLOCK)                                
                                 INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID                                                                 
                                 INNER JOIN TmpMiles TM on TM.RequirementID=RM.RequirementID                                                                
                            WHERE RM.CompanyID = @CompanyID                                
                        AND TM.Miles<=@Miles                                
                                  AND EXISTS                                
                            (                                
                                SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                            )                                
                            UNION                                
                            SELECT RM.RequirementID                                
                            FROM RequirementMaster RM WITH (NOLOCK)                                
                                 LEFT OUTER JOIN RequirementOtherLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID                                
                                 INNER JOIN TmpMiles TM on TM.RequirementID=RM.RequirementID                                   
                            WHERE RM.CompanyID = @CompanyID                                
                                  AND TM.Miles<=@Miles                                
                                  AND EXISTS                                
                            (                                
     SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                 );                                
                     SET @SCNT = @SCNT + 1;                                
                 END;                                
                               
        ------ Client Wise Search -----------                                
        IF @ClientIDs IS NOT NULL                                
            AND @ClientIDs <> ''                                
        BEGIN                       
            --  PRINT 'clientID';                                
            INSERT INTO #BasicSearchRequirement                                
            SELECT DISTINCT                                
                RM.RequirementID                                
            FROM RequirementMaster RM WITH (NOLOCK)                                
            INNER JOIN DBO.Split(@ClientIDs, ',')clients           
            ON clients.data=rm.ClientID                                
            WHERE RM.CompanyID = @CompanyID                                
            --AND RM.ClientID = @ClientID                                
            AND EXISTS                                
            (                                
                SELECT 1                                
                FROM #BasicSearchRequirementID                                
                WHERE RequirementID = rm.RequirementID                                
            );                                
            SET @SCNT = @SCNT + 1;                                
        END;               
                                
        -----Rangam Category Wise Searc-------------- //Added By sweta Rana - 21-12-2020                                
        IF @RangamCategoryIDs IS NOT NULL                                
            AND @RangamCategoryIDs <> ''                                
        BEGIN                                
                                    
            --  PRINT 'clientID';                                
            INSERT INTO #BasicSearchRequirement                                
            SELECT DISTINCT                                
                RM.RequirementID                                
            FROM RequirementMaster RM WITH (NOLOCK)                                
            INNER JOIN DBO.Split(@RangamCategoryIDs, ',')rangamcategory                                
            ON rangamcategory.data=rm.CategoryID                                
            WHERE RM.CompanyID = @CompanyID                                
            --AND RM.ClientID = @ClientID                                
            AND EXISTS                                
            (                                
                SELECT 1                                
                FROM #BasicSearchRequirementID                                
                WHERE RequirementID = rm.RequirementID                                
            );                                
            SET @SCNT = @SCNT + 1;                                
        END;                                
                                
        --------Client Category Wise Search------------//Added By sweta Rana - 21-12-2020                        
        IF @ClientCategory IS NOT NULL                                
                AND @ClientCategory <> ''                     
        BEGIN                                
            DECLARE @Searchclientcategory varchar(2000)                                
            SET  @Searchstring= (SELECT dbo.udf_ProperStringforFullTextSearch(@ClientCategory))                                
                                    
            --  PRINT 'clientID';                                
            INSERT INTO #BasicSearchRequirement                                
            SELECT DISTINCT                                
                RCD.RequirementID                                
            FROM RequirementCategoryDetail RCD WITH (NOLOCK)                                
            --INNER JOIN DBO.Split(@ClientCategory, ',')clientcategory                                
            --  ON RCD.RequirementClientCategory like '%'+ clientcategory.data+'%'                                
            INNER JOIN RequirementMaster RM WITH(NOLOCK)                                
            ON RCD.RequirementID=RM.RequirementID                                
            WHERE  EXISTS(Select 1 from DBO.Split(@ClientCategory, ',') Where PATINDEX('%'+ data+'%',RequirementClientCategory) >= 1)                               
            AND EXISTS                            
            (                                
                SELECT 1                                
                FROM #BasicSearchRequirementID                                
                WHERE RequirementID = rm.RequirementID                                
            );                                
            SET @SCNT = @SCNT + 1;                                
        END;                                
                                
        ------ Requirement Status Wise Search -----------                                
        IF @StatusIDs IS NOT NULL                                
            AND @StatusIDs <> ''                                
        BEGIN                                
            --  PRINT 'statusID';                                
            INSERT INTO #BasicSearchRequirement                                
            SELECT DISTINCT                                
                RM.RequirementID                                
            FROM RequirementMaster RM WITH (NOLOCK)                                
            INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID                                
            INNER JOIN DBO.Split(@StatusIDs, ',')statusid  ON statusid.data=RST.StatusID                                
            WHERE RM.CompanyID = @CompanyID                                
                    -- AND RST.StatusID = @StatusID                                
                    AND EXISTS                                
            (                                
                SELECT 1                                
            FROM #BasicSearchRequirementID                                
                WHERE RequirementID = rm.RequirementID                                
            );                                
            SET @SCNT = @SCNT + 1;                                
        END;               
                
        ------ Requirement Date Range Wise Search -----------                                
        IF @StartDate IS NOT NULL                                
            AND @StartDate <> 0                                
        BEGIN                                
            IF @FromAdminHeader=1                                 
            BEGIN                                
                INSERT INTO #BasicSearchRequirement                                
                SELECT DISTINCT                                
                    RM.RequirementID                                
                FROM RequirementMaster RM WITH (NOLOCK)                                
                LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID                                
                WHERE RM.CompanyID = @CompanyID       
                AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate                                
                AND EXISTS                                
                (                                
                SELECT 1                                
                FROM #BasicSearchRequirementID                                
                WHERE RequirementID = rm.RequirementID                                
                );                                
                SET @SCNT = @SCNT + 1;                                
            END                                
        ELSE                                
        BEGIN                                
            INSERT INTO #BasicSearchRequirement                                
            SELECT DISTINCT                                
                RM.RequirementID                                
            FROM RequirementMaster RM WITH (NOLOCK)                                
            LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID                                
            WHERE RM.CompanyID = @CompanyID                                
            AND CONVERT(DATE, isnull(RD.ModifiedDate, isnull(rm.ModifiedDate, rm.CreatedDate))) BETWEEN CONVERT(DATE, @StartDate) AND CONVERT(DATE, @EndDate)                                
            AND EXISTS                                
            (                                
                SELECT 1                                          FROM #BasicSearchRequirementID                                
                WHERE RequirementID = rm.RequirementID                                
            );                                
            SET @SCNT = @SCNT + 1;                                
        END                                
        END;                                
        
  ------ Account Manager of Requirement Search -----------                                
        IF @AccountManagerID IS NOT NULL                                
        AND @AccountManagerID <> 0                                
        BEGIN                                
                --     PRINT 'AccountManagerID';                                
                     INSERT INTO #BasicSearchRequirement                               
                            SELECT DISTINCT                                
                                   RM.RequirementID                                
                            FROM RequirementMaster RM WITH (NOLOCK)                                
                                 INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID                                
                            WHERE RM.CompanyID = @CompanyID                    
                                  AND RUT.AccountManager = @AccountManagerID                                
    AND EXISTS                                
                            (                                
          SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                            );                                
                     SET @SCNT = @SCNT + 1;                                
                 END;          
                         
        ------ VMS Manager of Requirement Search -----------                                
        IF @VMSManagerID IS NOT NULL                                
            AND @VMSManagerID <> 0                                
        BEGIN                                
            --   PRINT 'VMSManagerID';                                
            INSERT INTO #BasicSearchRequirement                                
            SELECT DISTINCT                                
                    RM.RequirementID                                
            FROM RequirementVMSManager RM WITH (NOLOCK)                                
   INNER JOIN ClientContactTxn RUT WITH (NOLOCK) ON RUT.ClientContactTxnID = RM.ClientContactTxnID                                
            WHERE RM.CompanyID = @CompanyID                
                    AND RUT.ClientContactTxnID = @VMSManagerID                                
            AND EXISTS                                
                    (                                
                        SELECT 1                                
                        FROM #BasicSearchRequirementID                                
                        WHERE RequirementID = rm.RequirementID                                
                    )                                
            UNION                                 
           SELECT DISTINCT RequirementID FROM RequirementAssignTxn a Where a.UserID= @TeamLeadID                                 
            AND a.CompanyID = @CompanyID                                
            AND EXISTS                                
            (                                
             SELECT 1                                
             FROM #BasicSearchRequirementID                                
             WHERE RequirementID = a.RequirementID                                
            )                                 
                                
            SET @SCNT = @SCNT + 1;                                
        END;            
                
        ------ Team Lead of Requirement Search -----------                                
        IF @TeamLeadID IS NOT NULL                                
        AND @TeamLeadID <> 0                                
        BEGIN                                
                   --  PRINT 'TeamLeadID';                                
              INSERT INTO #BasicSearchRequirement                                
                            SELECT DISTINCT                                
                                   RM.RequirementID                                
   FROM RequirementMaster RM WITH (NOLOCK)                                
     INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID                                
                            WHERE RM.CompanyID = @CompanyID                                
                                  AND RUT.TeamLead = @TeamLeadID                                
                                  AND EXISTS                                
                            (                                
                                SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                )                                
       union                                 
        SELECT  DISTINCT                                
                                   RM.RequirementID                                
                            FROM RequirementMaster RM WITH (NOLOCK)                                
                                 INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID                                
 WHERE RM.CompanyID = @CompanyID                                
                                  AND RUT.UserID = @TeamLeadID                                
                                  AND rut.IsRequirementAssignedActive = 1                                
                                  AND EXISTS                                
                            (                                
                                SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                            );                                
                 SET @SCNT = @SCNT + 1;                                
                 END;                   
                         
        ------ Recruiter of Requirement Search -----------                                
        IF @RecruiterID IS NOT NULL                                
        AND @RecruiterID <> 0                                
        BEGIN                                
                   --  PRINT 'RecruiterID';                                
                     INSERT INTO #BasicSearchRequirement                                    
                            --SELECT DISTINCT RM.RequirementID FROM RequirementMaster RM WITH (NOLOCK)                                
                            -- INNER JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID                                
                         -- WHERE RM.CompanyID=@CompanyID                                 
                -- AND RUT.TeamLead = @RecruiterID                                
                            --UNION                                 
                            SELECT DISTINCT                                
                                   RM.RequirementID                              
                            FROM RequirementMaster RM WITH (NOLOCK)                                
                                 INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID                                
                            WHERE RM.CompanyID = @CompanyID                                
                                  AND RUT.UserID = @RecruiterID                                
                                  AND rut.IsRequirementAssignedActive = 1                                
            AND EXISTS                                
                            (                                
                                SELECT 1                                
                                FROM #BasicSearchRequirementID                   
                     WHERE RequirementID = rm.RequirementID                                
                        );                               
                     SET @SCNT = @SCNT + 1;                                
                 END;                                
                                
        ------ Service Delivery Manager of Requirement Search ---------Sweta Rana -15-10-2019                                
        IF @SDMID IS NOT NULL                                
        AND @SDMID <> 0                                
        BEGIN                                
                   --  PRINT 'Service Delivery Manager ID';                                
                     INSERT INTO #BasicSearchRequirement                                
                            SELECT DISTINCT                                
                                   RM.RequirementID                                
                            FROM RequirementMaster RM WITH (NOLOCK)                                
                                 INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID                                
                            WHERE RM.CompanyID = @CompanyID                                
                                  AND RUT.SDMID = @SDMID                                
                                  AND EXISTS                                
                            (                                
                                SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                            );                                
             SET @SCNT = @SCNT + 1;                                
  END;                                
                                
        ------Director Serice Delivery ---Sweta Rana -- 22-12-2020                                
        IF @DSDID IS NOT NULL                                
    AND @DSDID <> 0                                
        BEGIN                                
                   --  PRINT 'Service Delivery Manager ID';                                
                     INSERT INTO #BasicSearchRequirement                                
            SELECT DISTINCT                                
                                   RM.RequirementID                                
                            FROM RequirementMaster RM WITH (NOLOCK)                                
                                 INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID                                
WHERE RM.CompanyID = @CompanyID                                
                                  AND RUT.DSDID = @DSDID                                
                                  AND EXISTS                                
                            (                                
                                SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                            );                                
                     SET @SCNT = @SCNT + 1;                                
                 END;                                
                                
        IF @IsVetsRequirement = 1                                
        BEGIN                                
                   --  PRINT 'IsVetsRequirement';                                
                     INSERT INTO #BasicSearchRequirement                                
                            SELECT DISTINCT                                
                                   RM.RequirementID        
                            FROM RequirementMaster RM WITH (NOLOCK)                                
                            WHERE RM.CompanyID = @CompanyID                                
                                  AND RM.IsVetsRequirement = @IsVetsRequirement;                                               SET @SCNT = @SCNT + 1;                                
                 END;                                
                                
        IF @IsJobPostOnZipRecruiter > 0                                 
        BEGIN                                
    --  PRINT '@IsJobPostOnZipRecruiter';                                
                     INSERT INTO #BasicSearchRequirement                                
                            SELECT DISTINCT                                
                                   RM.RequirementID                                
         FROM RequirementMaster RM WITH (NOLOCK)                              
  WHERE RM.CompanyID = @CompanyID                                
                                  AND RM.IsJobPostInZipRecruiter = @IsJobPostOnZipRecruiter                            
       AND EXISTS                                
                            (                                
                                SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                            );                                
                     SET @SCNT = @SCNT + 1;                                
    END                                
                                
        IF @IsJobRemote > 0                                 
        BEGIN                                
    --  PRINT '@IsJobRemote';                                
                     INSERT INTO #BasicSearchRequirement                                
                            SELECT DISTINCT                                
                                   RM.RequirementID                                
                            FROM RequirementMaster RM WITH (NOLOCK)                           
                            WHERE RM.CompanyID = @CompanyID                                
                                  AND RM.IsRemoteLocation = @IsJobRemote                              
      AND EXISTS                                
                            (                                
                                SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                            );                                
                     SET @SCNT = @SCNT + 1;                                
    END                       
                                
        IF @IsPriorityHigh > 0  --- when Leader Board is selected this will execute                                 
        BEGIN                                
    --  PRINT '@IsJobRemote';                                
             INSERT INTO #BasicSearchRequirement                                
      SELECT DISTINCT                                
                                   RM.RequirementID                                
                            FROM RequirementMaster RM WITH (NOLOCK)                                
            INNER JOIN RequirementPointsTxn RPT WITH(NOLOCK) ON RPT.RequirementID = RM.RequirementID                                
   WHERE RM.CompanyID = @CompanyID                                
                                  AND (RPT.Points >=76 AND RPT.Points <=100)                             
      AND EXISTS                                
                    (                                
                                SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                            );                                
                     SET @SCNT = @SCNT + 1;                                
    END                                
                                
        IF @ZeroSubmissionRequirement > 0                                 
        BEGIN                                
              INSERT INTO #BasicSearchRequirement                                
  SELECT DISTINCT                                
                          RM.RequirementID                                
                   FROM RequirementMaster RM WITH (NOLOCK)                              
                   INNER JOIN vw_RequirementActionStatus VRAS WITH (NOLOCK)                              
                ON VRAS.RequirementID = RM.RequirementID and RM.CompanyID = @CompanyID                                 
          WHERE  ((Submission + Shortlisted + Interview + [Offer Received] +[Offer Accepted])=0)                            
     AND EXISTS    (                                
                                SELECT 1                                
                                FROM #BasicSearchRequirementID                                
                                WHERE RequirementID = rm.RequirementID                                
                      );                                
                                   
      SET @SCNT = @SCNT + 1;                                
    END;                              
                                
        ------ Department of Requirement Search -----------                  
        IF @DepartmentID IS NOT NULL                  
            AND @DepartmentID <> 0                  
        BEGIN                  
                     INSERT INTO #BasicSearchRequirement                  
                            SELECT DISTINCT                  
                           RM.RequirementID                  
                            FROM RequirementMaster RM WITH (NOLOCK)                  
                                 WHERE RM.DepartmentID = @DepartmentID                  
SET @SCNT = @SCNT + 1;                  
                 END;                  
                
        -------- Hiring Manager Filter ---------------------                  
        IF @ClientHiringManagerID IS NOT NULL AND @ClientHiringManagerID > 0                  
        BEGIN                  
            INSERT INTO #BasicSearchRequirement                  
                            SELECT DISTINCT                  
                                   RM.RequirementID                  
                            FROM RequirementMaster RM WITH (NOLOCK)                  
       INNER JOIN RequirementHiringManagerTxn RHM WITH(NOLOCK) ON RM.RequirementID = RHM.RequirementID                  
                                 WHERE RHM.ClientHiringManagerID in (@ClientHiringManagerID)                  
                     SET @SCNT = @SCNT + 1;                  
     END              
             
        ------ Requirement Job TYpe Wise Search -----------                  
        ----Senha 12-04-2022                  
        IF @JobTypeIDs = '0' OR @JobTypeIDs = ''                  
        BEGIN                  
    SET @JobTypeIDs = NULL;                  
    END            
            
        IF @JobTypeIDs IS NOT NULL                  
        BEGIN                  
            INSERT INTO #BasicSearchRequirement                  
                SELECT DISTINCT                  
                        RM.RequirementID                  
                FROM RequirementMaster RM WITH (NOLOCK)                  
                WHERE RM.JobTypeID IN (SELECT CAST(data AS INT) FROM dbo.Split(@JobTypeIDs,','))                  
                AND EXISTS         
                (                  
                    SELECT 1                  
         FROM #BasicSearchRequirementID                  
                    WHERE RequirementID = rm.RequirementID                  
                );                  
            SET @SCNT = @SCNT + 1;                  
                        
        END;                  
 ---------------------------------------------------------------                 
        ;WITH CTE                                
                  AS (SELECT ROW_NUMBER() OVER(PARTITION BY RequirementID ORDER BY RequirementID) RN,                                
                             RequirementID                                
                      FROM #BasicSearchRequirement)                                
                  INSERT INTO #TempRequirementIDs(RequirementID, Cnt)                                
                  SELECT CTE.RequirementID, Count(1) Over() Cnt                                
                         FROM CTE WITH (NOLOCK)                            
        INNER JOIN RequirementMASter RM WITH (NOLOCK) ON CTE.RequirementID=rm.RequirementID                                
        LEFT JOIN                                 
   (                                
          SELECT  RequirementID, MAX(PriorityDateFrom)AS PriorityDateFrom,IsPriority FROM RequirementPriorityStartDate WITH (NOLOCK) WHERE IsPriority=1                                 
          GROUP BY RequirementID,IsPriority                                  
        )ReqPriorSort ON ReqPriorSort.RequirementID = RM.RequirementID                                
        LEFT JOIN RequirementPointsTxn RPT WITH(NOLOCK) ON RPT.RequirementID = RM.RequirementID                                
        INNER JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID                                     
        LEFT JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID                                 
                                
                         WHERE RN = @SCNT                                
        AND RM.IsRAR = @IsRAR                                 
        ORDER BY CASE                                
                          WHEN @OrderBy = 'JobTitleText'                                
                               AND @SortBy = 'ASC'                                
                          THEN JT.JobTitleText          
                      END ASC,                                
                      CASE                                
                          WHEN @OrderBy = 'JobTitleText'                                
                               AND @SortBy = 'DESC'                                
                          THEN JT.JobTitleText                                
                      END DESC,                            
                      CASE                                
                          WHEN @OrderBy = 'ClientName'                     
                               AND @SortBy = 'ASC'                                
                          THEN CLM.ClientName                                
                      END ASC,                                
                      CASE                                
                          WHEN @OrderBy = 'ClientName'                                
                               AND @SortBy = 'DESC'                                
                          THEN CLM.ClientName                                
                      END DESC,                                
                      CASE                                
                          WHEN @OrderBy = 'DueDate'                                
                     AND @SortBy = 'ASC'                                
                          THEN CAST(ISNULL(RM.DueDate, RM.RequirementCloseTentativeDate) AS DATE)                                
                      END ASC,                                
      CASE                                
                          WHEN @OrderBy = 'DueDate'                                
                               AND @SortBy = 'DESC'                                
                          THEN CAST(ISNULL(RM.DueDate, RM.RequirementCloseTentativeDate) AS DATE)                                
                      END DESC,                                
                      CASE                                
                          WHEN @OrderBy = 'ClientJobCode'                                
                               AND @SortBy = 'ASC'                                
                        THEN RM.ClientJobCode                                
                      END ASC,                                
      CASE                                
                          WHEN @OrderBy = 'ClientJobCode'                                
                               AND @SortBy = 'DESC'                                
         THEN RM.ClientJobCode                                
                      END DESC,                                
                                
                       CASE                                 
        WHEN @OrderBy = 'PriorityDateFrom'                                 
        AND @SortBy ='ASC'                                THEN  ReqPriorSort.RequirementID                                 
     END ASC,                                
     CASE                                 
        WHEN @OrderBy = 'PriorityDateFrom'                                
        AND @SortBy = 'ASC'                                
        THEN RPT.Points                                 
        END ASC,                                
      CASE                                 
        WHEN @OrderBy = 'PriorityDateFrom'                                 
        AND @SortBy='DESC'                                 
      THEN  ReqPriorSort.RequirementID                                 
     END DESC,                                
                      CASE                                
                          WHEN @OrderBy = 'PriorityDateFrom'                                
                               AND @SortBy = 'DESC'                                
                          THEN RPT.Points                                
                      END DESC,                                
                      CASE                                
                          WHEN @OrderBy = 'CreatedDate'                                
                    AND @SortBy = 'DESC'                                
                          THEN RM.CreatedDate                                
                      END DESC,                                
                      CASE                                
WHEN @OrderBy = 'CreatedDate'                                
                         AND @SortBy = 'ASC'                                
                          THEN RM.CreatedDate                                
                      END ASC                                
        --        OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY                                
                                            
     --OPTION (MAXRECURSION 0)                                
             ----------- Search Based on All Requirement                                  
                                
    ---SElect * from #TempRequirementIDs ---- Testing Purpose...                                
                                
                                
        SELECT RM.RequirementID,                                
            RequirementCode = CASE                                
                WHEN(CLM.ClientName LIKE '%ITCS%'                            
                    AND (RM.ClientJobCode IS NOT NULL                                
                        OR RM.ClientJobCode <> ''))                                
                THEN RM.RequirementCode+' - '+RM.ClientJobCode                                
                ELSE RM.RequirementCode                                
                END, -- FOR DOITT - ITCS4 client                                
            AM.BaseAddress AS MainAddress,                                
   AM.CityName,                                
            AM.StateName,                                
            AM.ZIPCode,                                
            JT.JobTitleText,                                
            CLM.ClientName,                            
            RD.CreatedDate,                                
            RD.ModifiedDate,                                
            SearchString = STUFF(                                
            (                                
                SELECT ', '+SearchString                                
                FROM RequirementSearchString RSS WITH (NOLOCK)                                 
                -----START Added by Nehal T - 06/12/2017 ----                                
                WHERE RequirementSearchStringID IN                                
(                                
                    SELECT MIN(RequirementSearchStringID)                                
                  FROM RequirementSearchString RSSS WITH (NOLOCK)                                
                    WHERE RSSS.RequirementID = RM.RequirementID                                
                    GROUP BY SearchString                                
)                                
                FOR XML PATH('')                                
            ), 1, 1, ''),                                
            RUC.RequirementUpdateClientText,                   
            RR.BillRateFromClient,                                
            RR.PayRateToCandidate,                                
    --rr.MaxPayRate as PayRateToCandidate,                                
            PRT.PayRateTypeText,                                
            --RequirementCloseTentativeDate = isnull(FORMAT(RM.DueDate, 'MM/dd/yyyy'), FORMAT(RM.RequirementCloseTentativeDate, 'MM/dd/yyyy')),                                
   RequirementCloseTentativeDate = CONCAT( CONVERT(varchar(10), ISNULL(DueDate,RequirementCloseTentativeDate  ),101)  ,' ', format(ISNULL(DueDate,RequirementCloseTentativeDate  ),'hh:mm tt')),                       
            Owners = STUFF(                                
            (                                
                SELECT ', '+UM.DisplayUserName                                
                FROM RequirementAssignTxn RAS WITH (NOLOCK)                                
   INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAS.USERID         
       INNER JOIN RoleMaster RLM WITH (NOLOCK) ON RLM.RoleID = UM.RoleID        
                WHERE ras.IsRequirementAssignedActive = 1   and RLM.CompanyUserTypeID = 1                             
                    AND RAS.RequirementID = RM.RequirementID                                
                FOR XML PATH('')                                
            ), 1, 1, ''),                                
            TotalRejected = CASE WHEN @PermissionID = 0  THEN vRJT.TotalRejected ELSE vRJT.TotalRejected+vRJT.RangamWorksTotalRejected END ,                                
            TotalSubmission = CASE WHEN @PermissionID = 0  THEN TSubmission.TotalSubmission ELSE TSubmission.TotalSubmission+TSubmission.RangamWorksSubmission END ,                                
   ReadyToSubmit = CASE WHEN @PermissionID = 0  THEN RTS.ReadyToSubmit ELSE RTS.ReadyToSubmit+ RTS.RangamWorksReadyToSubmit END ,                                
            ActiveSubmission = ISNULL(ASb.ActiveSubmission, 0),                                
            RequiredSubmission = ISNULL(CASE                                
                WHEN PositionsOpened = 0                         
                        OR PositionsOpened IS NULL                                
                THEN CASE                                
                            WHEN Slots = 0                                
                                OR Slots IS NULL                                
                            THEN 1 - (ISNULL(ASb.ActiveSubmission, 0))                                
                            ELSE Slots - (ISNULL(ASb.ActiveSubmission, 0))                                
                        END                                
                ELSE CASE                                
                            WHEN Slots = 0                                
                                OR Slots IS NULL                                
                            THEN PositionsOpened - (ISNULL(ASb.ActiveSubmission, 0))                                
                            ELSE(PositionsOpened * Slots) - (ISNULL(ASb.ActiveSubmission, 0))                                
                        END                                
    END, 0),                                
            ReqPriorSort.IsPriority,                                
   Approved = CONVERT(        BIT, (CASE                                
                                                    WHEN RUT.IsTLApproved = 1                                
             THEN 1                                
                                                    ELSE 0                                
               END)),                                
            ST.StatusName,                                
            RM.DueDate,                                
            IsPipelineReq = CASE                                
                                WHEN EXISTS                       
          (                                
           SELECT 1                         
           FROM RequirementPipelineTxn WITH (NOLOCK)                                
           WHERE PipeLinedRequirementID = rm.RequirementID                                
          )                       
                                THEN 1                                
       ELSE 0                                
                            END,                                
            rm.IsVetsRequirement,                                
            TeamLeadName = TLUM.DisplayUserName,                                
            AccountManagerName = AMUM.DisplayUserName,   
			SDMName = SDM.DisplayUserName,
            CallConfirmedOnPriorityCount = 0,            
            Requirement24hrswith0Submissions = 0,            
            Requirement24hrswithHighPriority = 0,            
            ApprovedCount = 0,             
            IsPriorityCount = 0,            
            RPT.Points,                             
            ModifiedBy = UM.DisplayUserName,                                
            MailOut=(select COUNT(1)              
      FROM EmailToCandidate etc WITH (NOLOCK)              
      LEFT JOIN EmailToCandidateTxn ETXN1 WITH (NOLOCK) ON ETXN1.EmailToCandidateID = etc.EmailToCandidateID              
  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = etc.UserID              
      WHERE etc.RequirementID = rm.RequirementID              
        AND etc.CompanyID = @CompanyID              
        AND (              
        (@IsUserRole23 = 1 AND UM.RoleID = 23) OR              
        (@IsUserRole23 = 0 AND @IsNotRangamCares = 1 AND UM.RoleID <> 23) OR              
        (@IsUserRole23 = 0 AND @IsNotRangamCares = 0)              
         )              
      AND (                
        -- Case 1: Login user PermissionID = 0          
        (@PermissionID = 0           
             AND (          
                    (ETXN1.CandidateID IS NULL           
                        AND NOT EXISTS (          
                            SELECT 1           
                            FROM UserPermission UP WITH (NOLOCK)          
                            WHERE UP.UserID = etc.UserID          
                              AND UP.PermissionID = @CheckPermissionID          
                        )          
                    )          
                    OR          
                    (ETXN1.CandidateID IS NOT NULL           
                        AND NOT EXISTS (                
                            SELECT 1                 
                            FROM CandidateRangamworksTxn cr WITH (NOLOCK)                
                            WHERE cr.CompanyID = ETXN1.CompanyID           
                              AND cr.CandidateID = ETXN1.CandidateID              
                        )          
                    )          
                 )          
        )                
          
        OR                
          
        -- Case 2: Login user PermissionID > 0          
        (@PermissionID > 0           
             AND 1=1          
        )                
      )                
   )        
        
   ,MailIn=(SELECT  COUNT(1)              
    FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)              
    INNER JOIN EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK)              
     ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID              
    WHERE rvcRe.RequirementID = RM.RequirementID              
      AND rvc.CompanyID = @CompanyID              
      AND rvc.EmailFolderID NOT IN (              
      SELECT ID FROM @ExcludeFolderIds)              
    AND (                
      (@PermissionID = 0 AND NOT EXISTS (                
       SELECT 1                 
       FROM CandidateRangamworksTxn cr WITH (NOLOCK)                
       INNER JOIN EmailReceiveFromSvcCandidate CC WITH(NOLOCK)              
        ON CC.CandidateID=CR.CandidateID              
       WHERE cr.CompanyID = rvc.CompanyID AND   CC.EmailReceiveFromSvcID=RVC.EmailReceiveFromSvcID              
      ))                
      OR                
      (@PermissionID > 0 AND 1=1)                
      )  )        
        
   ,TotalSMS=(SELECT COUNT(1)              
      FROM SMSMaster sms WITH (NOLOCK)              
      LEFT JOIN UserMaster um WITH (NOLOCK) ON um.UserID = sms.UserID              
      WHERE sms.RequirementID = RM.RequirementID              
        AND sms.CompanyID = @CompanyID              
        AND (              
        -- For RoleID = 23              
        (@IsUserRole23 = 1 AND um.RoleID = 23)              
        OR              
        -- For RoleID <> 23 and IsRangamCares = 0              
        (@IsUserRole23 = 0 AND @IsNotRangamCares = 1 AND um.RoleID <> 23)              
      OR              
        -- For IsRangamCares = 1 (ignore RoleID filter)              
        (@IsUserRole23 = 0 AND @IsNotRangamCares = 0)              
         )              
       AND (                
      (@PermissionID = 0 AND NOT EXISTS (                
       SELECT 1                 
       FROM CandidateRangamworksTxn cr WITH (NOLOCK)                
       WHERE cr.CandidateID = sms.CandidateID             
         AND cr.CompanyID = sms.CompanyID                
      ))                
      OR                
      (@PermissionID > 0 AND 1=1)                
      )),TotalCall=(SELECT COUNT(1)              
      FROM CallConversation cc WITH (NOLOCK)              
      INNER JOIN CandidateCallConversationTxn ccTxn WITH (NOLOCK) ON ccTxn.CallConversationID = cc.CallConversationID              
      LEFT JOIN UserMaster um WITH (NOLOCK) ON um.UserID = ccTxn.UserID              
      WHERE ccTxn.RequirementID = RM.RequirementID              
        AND ccTxn.CompanyID = @CompanyID              
        AND (              
        (@IsUserRole23 = 1 AND UM.RoleID = 23) OR              
        (@IsUserRole23 = 0 AND @IsNotRangamCares = 1 AND UM.RoleID <> 23) OR              
        (@IsUserRole23 = 0 AND @IsNotRangamCares = 0)              
         )            
      AND (                
      (@PermissionID = 0 AND NOT EXISTS (                
       SELECT 1                 
       FROM CandidateRangamworksTxn cr WITH (NOLOCK)                
       WHERE cr.CandidateID = ccTxn.CandidateID                
         AND cr.CompanyID = ccTxn.CompanyID                
      ))                
      OR                
      (@PermissionID > 0 AND 1=1)                
      ))        
   ,CallConfirmedOnPriority =                                
   (                                
    SELECT COUNT(0)                                
    FROM Selection S WITH (NOLOCK)                                
     LEFT JOIN                                
    (                                 
                SELECT CandidateID,                                
                    RequirementID,                                
                    COUNT(0) AS cnt                                
                FROM CandidateCallConversationTxn cct WITH (NOLOCK)         
     GROUP BY CandidateID,                                
                        RequirementID                                
    ) CCall ON CCall.CandidateID = s.CandidateID                                
                    AND CCall.RequirementID = s.RequirementID                                
    WHERE s.PriorityID = 1                                
                AND s.RequirementID = rm.RequirementID                                
                AND CCall.cnt IS NULL         
      AND (                
      (@PermissionID = 0 AND NOT EXISTS (                
       SELECT 1                 
       FROM CandidateRangamworksTxn cr WITH (NOLOCK)                
       WHERE cr.CandidateID = s.CandidateID                
         AND cr.CompanyID = s.CompanyID                
      ))                
      OR                
      (@PermissionID > 0 AND 1=1)                
      )        
   )             
                                
            ,TotalCount = COUNT(RM.RequirementID) OVER(),                                
            RequirementSkills =    '',                                
            --        (                                
                                               
                                
--SELECT [dbo].[fn_GetSkillsStringByRequirmentID] ( RM.RequirementID )                                
--        ),                                
            PriorityComment = STUFF(                                
            (                                
                SELECT '+, '+RPS.Comments+'--'+CONVERT( NVARCHAR, RPS.PriorityDateFrom, 101)+'--'+ ISNULL(UMM.DisplayUserName,'')                                
                FROM RequirementPriorityStartDate RPS WITH (NOLOCK)                                 
                LEFT JOIN UserMaster UMM WITH(NOLOCK) ON RPS.CreatedBy = UMM.UserID                                
                WHERE RPS.RequirementID = RM.RequirementID                                
                ORDER BY RPS.PriorityID DESC                                
                FOR XML PATH('')                                
            ), 1, 2, '')                                
        ,J.JobTypeID                           
        ,RI.AAI                                
        ,RI.TAI                            
        ,RM.RequirementDuration                                
        ,rm.RequirementOpenDate                                
        ,club.ClubName                                
        ,PCM.PriorityCategoryName                                
        ,CASE WHEN CAST(RM.CREATEDDATE AS DATE) BETWEEN @StartDate AND @EndDate THEN 'New Reqs' ELSE 'Old Reqs' END as ReqPriority                                
        ,CreatedTime=Convert(varchar,RM.CreatedDate,108)                                 
        ,CCM.CategoryName                                
        ,RM.ClientID                                
        ,ISNULL(Cur.CurrencySymbol,'$') AS CurrencySymbol                                
        ,ISNULL(RR.MinPayRate,0) as MinPayRate                                
        ,ISNULL(RR.PayRateToCandidate,0) as MaxPayRate                              
        ,RangamSiteRequirementURl= CAST(@RangamCareerURL+CAST(RM.RequirementID as varchar) as Varchar(MAX))                                
        ,CM.CountryName                                
        ,Department = (                  
        SELECT ISNULL(DepartmentName, '')                  
        FROM DepartmentMaster WITH (NOLOCK)                  
        WHERE DepartmentID = RM.DepartmentID                  
        ),                
        HiringManagers = STUFF(                  
        (                  
        SELECT CASE                  
            WHEN EXISTS                  
        (                  
            SELECT 1                  
            FROM DepartmentMaster DM WITH (NOLOCK)                  
            WHERE DM.DepartmentID = CHMM.DepartmentID                  
        )                  
            THEN ', '+CHMM.ClientHiringManagerName+' - '+                  
        (                  
            SELECT DM.DepartmentName                  
            FROM DepartmentMaster DM WITH (NOLOCK)                  
            WHERE DM.DepartmentID = CHMM.DepartmentID                  
        )                  
            ELSE ', '+CHMM.ClientHiringManagerName                  
            END                  
        FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)                  
        INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID                  
        WHERE RM.RequirementID = RHMT.RequirementID                  
        FOR XML PATH('')                  
        ), 1, 1, ''),                
        RM.JobTypeID,        
  CASE         
   WHEN (RR.PayRateToCandidate>=RTCM.ThresholdValue AND         
     RR.PayRateTypeID =1 AND         
     CAST(GETDATE() AS DATE) >= CAST(RTCM.EffectiveDate AS DATE))         
   THEN 1 ELSE 0 END        
  AS [IsHighThreshold]       
  ,IsReqSharedWithHireNYC = (    
   CASE     
    WHEN EXISTS (    
        SELECT 1    
        FROM SharedRequirementsTxn SRT WITH (NOLOCK)    
        WHERE SRT.RequirementID = RM.RequirementID    
          AND SRT.PortalNameID  = 15782    
          AND SRT.IsHighlighted = 1    
    )     
    THEN CAST(1 AS BIT)    
    ELSE CAST(0 AS BIT)      
 END    
)      
        FROM #TempRequirementIDs bsm                                
   INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID = rm.RequirementID                           
   LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID                                
   LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID                                
   LEFT OUTER JOIN UserMaster TLUM WITH (NOLOCK) ON RUT.TeamLead = TLUM.UserID                                
   LEFT OUTER JOIN UserMaster AMUM WITH (NOLOCK) ON RUT.AccountManager = AMUM.UserID  
   LEFT OUTER JOIN UserMaster SDM WITH (NOLOCK) ON RUT.SDMID = SDM.UserID  
   LEFT OUTER JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID                                
   LEFT OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID                                
   LEFT OUTER JOIN ClientAccountType CATM WITH (NOLOCK) ON CATM.ClientAccountTypeID = CLM.ClientAccountTypeID                               
   LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID                                
   LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID                                
   LEFT OUTER JOIN RequirementUpdateClient RUC WITH (NOLOCK) ON RUC.RequirementID = RM.RequirementID                                
   LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID                                
   LEFT OUTER JOIN PayRateTypeMaster PRT WITH (NOLOCK) ON PRT.PayRateTypeID = RR.PayRateTypeID                                
   LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID                                
   LEFT OUTER JOIN StatusMaster ST WITH (NOLOCK) ON RST.StatusID = ST.StatusID                                
   LEFT OUTER JOIN Beta_vw_TotalSubmission TSubmission WITH (NOLOCK) ON TSubmission.RequirementID = RM.RequirementID                                
   LEFT OUTER JOIN Beta_vw_ReadyToSubmit RTS WITH (NOLOCK) ON RTS.RequirementID = RM.RequirementID                                
   LEFT OUTER JOIN Beta_vw_ActiveSubmission ASb WITH (NOLOCK) ON ASb.RequirementID = RM.RequirementID                                
   LEFT OUTER JOIN Beta_vw_TotalRejected vRJT WITH (NOLOCK) ON vRJT.RequirementID = RM.RequirementID                                
   LEFT JOIN RequirementPointsTxn RPT WITH (NOLOCK) ON RPT.RequirementID = RM.RequirementID                                
   LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RM.ModifiedBy                                
   LEFT JOIN RequirementIndicator RI WITH(NOLOCK) ON RI.RequirementID = RM.RequirementID                                
   LEFT OUTER JOIN CategoryMaster CCM WITH(NOLOCK) ON CCM.CategoryID = RM.CategoryID                                
   LEFT OUTER JOIN ClubMaster club WITH(NOLOCK) ON club.ClubID= CCM.ClubID                                
   LEFT OUTER JOIN PriorityCategoryMaster PCM WITH(NOLOCK) ON PCM.PriorityCategoryID= CLM.PriorityCategoryID                                
   LEFT OUTER JOIN                                
   (                                
     SELECT RequirementID,                                
    MAX(PriorityDateFrom) AS PriorityDateFrom,                                
    IsPriority                                
     FROM RequirementPriorityStartDate WITH (NOLOCK)                                
     WHERE IsPriority = 1                                
     GROUP BY RequirementID,                                
     IsPriority                                
   ) ReqPriorSort ON ReqPriorSort.RequirementID = RM.RequirementID                                
   LEFT OUTER JOIN JobTypeMaster J WITH(NOLOCK) ON RM.JobTypeID=J.JobTypeID                                
   LEFT OUTER JOIN CurrencyMaster Cur WITH(NOLOCK) ON RM.CountryID = Cur.CountryID                                
   LEFT OUTER JOIN CountryMaster CM WITH(NOLOCK) ON RM.CountryID = CM.CountryID           
   LEFT JOIN RequirementThresholdConfigMaster RTCM WITH (NOLOCK) ON RTCM.CountryID = CM.CountryID and RTCM.IsActive = 1        
        WHERE ((@IsRAR = 1 and RM.IsRAR = @IsRAR) OR ((@IsRAR is null or @IsRAR = 0) and 1 = 1))        
        /*AND ((@HighBillRate is null or @HighBillRate = 0) and 1 = 1)        
            OR ((PRT.PayRateTypeText = 'Hourly' AND RR.BillRateFromClient >= 80)) */       
        ORDER BY ID                     
        OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY                               
                          
        OPTION(MAXRECURSION 0, RECOMPILE)                                
        ;                                 
                                
        DROP TABLE #BasicSearchRequirement;                                
        DROP TABLE #BasicSearchRequirementID;                                
        DROP TABLE #TempRequirementIDs;                                
                                
        -- UPDATE SearchQueryLog WITH(UPDLOCK)          
        --SET ComplationDate = Getdate()                                 
        --Where SearchQueryLog.SearchQueryLogId in (Select Req_SearchQueryLogId FROM @Req_SearchQueryLogId);                                
                                     
        SET NOCOUNT OFF;                                
    END TRY                                
    BEGIN CATCH                                
        EXEC uspErrorHandling;                                
        -- UPDATE SearchQueryLog WITH(UPDLOCK)                                 
        --SET ComplationDate = Getdate()                                 
        --Where SearchQueryLog.SearchQueryLogId in (Select Req_SearchQueryLogId FROM @Req_SearchQueryLogId);                 
    END CATCH;                                
END;

GO

