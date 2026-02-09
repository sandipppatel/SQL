
    
          
          
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_GetAll_QualifyingStage]          
          
/*          
Author      : Ravisha          
Created On  : 17 May 2024          
Description : AdminHeader Interview details.          
----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
| SrNo | UpdatedDate | UpdatedBy     | Description                                              |
|------|-------------|---------------|----------------------------------------------------------|
| 1    | 06/06/2025  | Brijesh       | Pfizer dashboard issue resolved                          |
| 2    | 06/08/2025  | Haresh Kyada  | Added Pfizer ClientID-based conditional filter logic     |
Pfizer ClientID Logic:
1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.
2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).
3. Else (for other clients), allow all (1 = 1).
4. Ensure RM.ClientID = @ClientID always.
============================================================================================*/

--DECLARE        
@PageNo INT = 1,          
@PageSize INT = 10,          
@ActionID INT = 0,          
@StartDate DATETIME =NULL,          
@EndDate DATETIME = NULL,           
@LocationID    VARCHAR(1000) = '0',          
@CompanyID INT = 0,          
@ClientID INT = 0,          
@RequirementID INT = 0,          
@UserID INT = 0,          
@DepartmentID   INT   = 0,          
@CostCenterNumber  VARCHAR(100) = NULL,          
@FilterBy int=0          
,@SearchText VARCHAR(150)=null          
,@FilterText VARCHAR(250)=NULL,        
@OrderBy       VARCHAR(50) = 'MultipleSelectionID',                    
@SortBy        BIT  = 0        
AS          
BEGIN          
 BEGIN TRY          
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;          
  SET NOCOUNT ON;          
  IF @PageSize IS NULL          
  BEGIN          
   SET @PageSize = 10;          
  END;          
  DECLARE @firstRecord INT;          
  SET @firstRecord = (@PageNo - 1) * @PageSize;          
          
         DECLARE @PfizerID INT=0  
 select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1    
          
  --IF @StartDate IS NULL          
  --BEGIN          
  -- SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()));          
  --END;          
  --IF @EndDate IS NULL          
  --BEGIN          
  -- SET @EndDate = GETDATE();          
  --END;          
          
    IF @ActionID = 0 OR @ActionID IS NULL OR @ActionID = 5          
    BEGIN          
    SET @ActionID = 31;          
    END          
          
    DECLARE @tblCondition as table(id int,data varchar(50))          
 DECLARE @Condition INT,@ColumnName varchar(50)          
   ,@Value varchar(50)          
          
   INSERT INTO @tblCondition (ID,data)          
   SELECT id,data FROM dbo.split(@FilterText,'_')           
          
          
   SELECT @Condition=data FROM @tblCondition WHERE Id=2          
   SELECT @ColumnName=data FROM @tblCondition  WHERE Id=1          
   SELECT @Value=data FROM @tblCondition  WHERE Id=3          
             
    IF (@SearchText IS NULL OR LTRIM(RTRIM(@SearchText)) = '')    
BEGIN    
    SET @SearchText = '"*"'    
END    
ELSE    
BEGIN    
    SET @SearchText = '"' + REPLACE(@SearchText, '"', '') + '"'  -- Ensures only one set of double quotes    
END    
   IF(@Value IS NULL)          
    BEGIN          
     SET @Value='""'          
    END          
   ELSE          
    BEGIN          
     SET @Value='"'+@value+'"'          
    END          
        
   IF @LocationID = 'null'          
                OR @LocationID = '0'          
                OR @LocationID = ''          
                OR @LocationID = '1'          
                 BEGIN          
                     SET @LocationID = NULL;          
                 END;          
             --DECLARE @tmpLocation TABLE(LocationID INT);          
             --IF(@LocationID IS NOT NULL)          
             --    BEGIN          
             --        INSERT INTO @tmpLocation(LocationID)          
             --               SELECT CAST(Data AS INT)          
             --               FROM dbo.Split(@LocationID, ',');          
             --    END;          
             --ELSE          
             --  BEGIN          
             --        INSERT INTO @tmpLocation(LocationID)          
             --               SELECT CityID          
             --               FROM CityMAster WITH (NOLOCK);          
             --    END;          
  IF(@ActionID = 32) -- FOR CANDIDATE INTERVIEW OR INTERVIEWS TILE REPORT          
  BEGIN          
  ;WITH CTE AS (SELECT DISTINCT             
     CASE          
    WHEN @CompanyID = 1 OR          
     (@CompanyID <> 1 AND          
     VGAH.IsVisible = 1) THEN VGAH.ClientName          
    ELSE '--'          
   END ClientName          
     ,ISNULL(VGAH.ClientContactName, '--') AS VendorManager          
     ,ISNULL(VGAH.ContactNumber, '') AS ContactNumber          
     ,VGAH.RequirementCode          
     ,VGAH.ClientJobCode          
     ,ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), VGAH.Email) AS CandidateName          
     ,(SELECT          
     dbo.udf_GetCandidateNameForMasking          
     (          
     VGAH.CandidateID,          
     (          
     CASE          
      WHEN @UserID <> 0 THEN @UserID          
      ELSE 0          
     END          
     ),          
     (          
     CASE          
      WHEN @RequirementID <> 0 THEN @RequirementID          
      ELSE VGAH.RequirementID          
     END          
     )          
     ))          
   AS CandidateNm        
     ,VGAH.Email          
     ,VGAH.Home          
     ,VGAH.Mobile          
     ,VGAH.Fax          
     ,VGAH.Work          
     ,VGAH.WorkExt          
     ,VGAH.ActionName AS CurrentAction          
     ,VGAH.ActionTakenDate          
     ,ISNULL(VGAH.DisplayUserName, '--') AS SubmittedFor          
     ,SubmittedBy = VGAH.DisplayUserName          
     ,VGAH.CandidateID          
     ,VGAH.RequirementID          
     ,VGAH.JobTitleText          
     ,IRM.InterviewResultText          
     ,IReminder.ReminderSendDate          
     ,IM.InterviewID          
     ,RC.UserID AS RCID          
     ,ReqLocation.City + ', ' + ReqLocation.StateShortName AS Location          
     ,VGAH.SelectionID          
     ,VGAH.CompanyID AS CandidateCompanyID          
     ,(SELECT          
     DisplayUserName          
    FROM UserMaster WITH (NOLOCK)          
    WHERE UserID = VGAH.AccountManager)          
   AS AccountManager,          
     HiringManagers = STUFF(          
                                          (          
                                              SELECT CONCAT('; ', CHMM.ClientHiringManagerName)          
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)          
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID          
                                              WHERE VGAH.RequirementID = RHMT.RequirementID          
                                              FOR XML PATH('')          
                                          ), 1, 1, ''),          
                    HiringManagerLocations = STUFF(          
                                                  (          
                                                      SELECT CASE          
                                                                 WHEN EXISTS          
                                                      (          
                                                          SELECT 1          
                                                          FROM ClientHiringManagerMaster aCHMM WITH (NOLOCK)          
                                                               LEFT JOIN ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID          
                                                               LEFT JOIN AddressMaster aCHADM WITH (NOLOCK) ON aCHADM.AddressID = aCHMCT.AddressID          
                                                               LEFT JOIN ZIPCodeMaster aCHZM WITH (NOLOCK) ON aCHZM.ZIPCodeID = aCHADM.ZIPCodeID          
                                                               LEFT JOIN CityMaster aCHCM WITH (NOLOCK) ON aCHCM.CityID = aCHZM.CityID          
                                                               LEFT JOIN StateMaster aCHSM WITH (NOLOCK) ON aCHSM.StateID = aCHCM.StateID          
                                                          WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID          
                              )          
                                                                 THEN '; '+          
                                                      (          
                                                          SELECT TOP 1 ISNULL(NULLIF(CONCAT(CHCM.CityName,           
                CASE WHEN CHCM.CityName <> '' AND CHSM.StateShortName <> '' THEN ', ' ELSE '' END          
                , NULLIF(CONCAT(CHSM.StateShortName, ''), '')), ' '), '--')          
                                         FROM ClientHiringManagerMaster aCHMM WITH (NOLOCK)          
                                                               LEFT JOIN ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID          
           LEFT JOIN AddressMaster aCHADM WITH (NOLOCK) ON aCHADM.AddressID = aCHMCT.AddressID          
                        LEFT JOIN ZIPCodeMaster aCHZM WITH (NOLOCK) ON aCHZM.ZIPCodeID = aCHADM.ZIPCodeID          
                                                               LEFT JOIN CityMaster aCHCM WITH (NOLOCK) ON aCHCM.CityID = aCHZM.CityID          
                                                               LEFT JOIN StateMaster aCHSM WITH (NOLOCK) ON aCHSM.StateID = aCHCM.StateID          
                                                          WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID          
           )          
                                                                 ELSE CONCAT('; ', '--')          
                                                             END          
                                                      FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)          
                                                           INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID          
                                                           LEFT JOIN ClientHiringManagerContactTxn CHMCT WITH (NOLOCK) ON CHMM.ClientHiringManagerID = CHMCT.ClientHiringManagerID          
                                                           LEFT JOIN AddressMaster CHADM WITH (NOLOCK) ON CHADM.AddressID = CHMCT.AddressID          
                                                           LEFT JOIN ZIPCodeMaster CHZM WITH (NOLOCK) ON CHZM.ZIPCodeID = CHADM.ZIPCodeID          
                                                           LEFT JOIN CityMaster CHCM WITH (NOLOCK) ON CHCM.CityID = CHZM.CityID          
                                                           LEFT JOIN StateMaster CHSM WITH (NOLOCK) ON CHSM.StateID = CHCM.StateID          
                                                      WHERE VGAH.RequirementID = RHMT.RequirementID          
                                                      FOR XML PATH('')          
                                                  ), 1, 1, ''),          
                    HiringManagerDepartments = STUFF(          
                                                    (          
                                                        SELECT CASE          
                                                                   WHEN EXISTS          
                                                        (          
                                                            SELECT 1          
                                                            FROM DepartmentMaster DM WITH (NOLOCK)          
                                                  WHERE DM.DepartmentID = CHMM.DepartmentID          
                                                        )          
                                                                   THEN '; '+          
                                                        (          
                                                            SELECT DM.DepartmentName          
                                                            FROM DepartmentMaster DM WITH (NOLOCK)          
           WHERE DM.DepartmentID = CHMM.DepartmentID          
                                                        )          
                                                                   ELSE CONCAT('; ', '--')          
                                                               END          
                                                        FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)          
                                                             INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID          
                                                WHERE VGAH.RequirementID = RHMT.RequirementID          
                                                        FOR XML PATH('')          
                                                    ), 1, 1, '')          
     ,ID.TimeZoneId          
     ,CASE          
    WHEN ID.InterviewDetailId IS NULL THEN FORMAT(IM.InterviewDateTime, 'MM/dd/yyyy') + ' ' + LOWER(FORMAT(CONVERT(DATETIME, CAST((SELECT TOP 1          
       ID.InterviewStartTime          
      FROM InterviewDetail ID WITH (NOLOCK)          
      WHERE ID.InterviewID = IM.InterviewID          
      ORDER BY ID.InterviewDetailID DESC)          
     AS DATETIME)), 'hh:mm tt'))          
    ELSE FORMAT((          
     CASE          
      WHEN ID.TimeZoneId = 15 OR          
       ID.TimeZoneId IS NULL THEN CONVERT(DATETIME, (CONVERT(NVARCHAR(10), ID.InterviewDateTime, 111) + ' ' + ID.InterviewStartTime))          
      ELSE [dbo].[UDF_ConvertLocalToLocalByTimezoneId](15, ID.TimeZoneId, CONVERT(DATETIME, (CONVERT(NVARCHAR(10), ID.InterviewDateTime, 111) + ' ' + ID.InterviewStartTime)))          
     END), 'MM/dd/yyyy HH:mm')          
   END AS 'InterviewDateTime'          
     ,ISNULL(TZ.Identifier, 'Eastern Standard Time') AS Identifier,          
     VGAH.MultipleSelectionID          
     ,DM.DepartmentName as JobDepartment, VGAH.CandidateCode,         
   ID.InterviewDetailID          
  FROM [VW_GeneralisedAdminHeader] AS VGAH WITH (NOLOCK)          
  INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = VGAH.JobTitleID        
  INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = VGAH.RequirementID        
            LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=VGAH.SelectionID AND subMS.ActionTaken=3          
   INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK)          
   ON IT.MultipleSelectionID = VGAH.MultipleSelectionID          
     --INNER JOIN dbo.InterviewDetail AS ID WITH (NOLOCK) ON ID.InterviewID = IT.InterviewID          
   INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK)          
   ON IT.InterviewID = IM.InterviewID          
   INNER JOIN dbo.InterviewResultMaster AS IRM WITH (NOLOCK)          
   ON IRM.InterviewResultID = IM.InterviewResultID          
   LEFT OUTER JOIN (SELECT          
    MAX(ReminderSendDate) AS ReminderSendDate          
      ,IR.InterviewID          
   FROM InterviewReminder IR WITH (NOLOCK)          
   GROUP BY IR.InterviewID) AS IReminder          
   ON IReminder.InterviewID = IM.InterviewID          
   LEFT JOIN UserMaster RC WITH (NOLOCK) ON RC.UserID = VGAH.ResourceCoordinator    
            LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID          
    
   LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID= VGAH.DepartmentID             
 INNER JOIN dbo.InterviewDetail AS ID WITH (NOLOCK)          
   ON ID.InterviewID = IM.InterviewID          
          
   --OUTER APPLY (SELECT TOP 1    *          
   --FROM InterviewDetail WITH (NOLOCK)          
   --WHERE InterviewID = IM.InterviewID          
   --ORDER BY InterviewDetailID DESC) ID          
          
   LEFT OUTER JOIN Timezone TZ WITH (NOLOCK) ON ID.TimeZoneId = TZ.ID          
  WHERE (VGAH.ActionTaken = 5) --AND VGAH.ActionID = 5          
  --AND (VGAH.ActionTaken NOT IN (8, 9, 10))          
  --BRIJESH CAB 10215          
  AND CAST(ID.InterviewDateTime AS DATE) BETWEEN CAST(ISNULL(@StartDate, ID.InterviewDateTime) AS DATE) AND CAST(ISNULL(@EndDate, ID.InterviewDateTime) AS DATE)          
   AND ((@PfizerID=@ClientID AND VGAH.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1)) 
   and RM.ClientID = @ClientID 
  AND (          
  (          
  (@RequirementID IS NULL          
  OR @RequirementID = 0)          
  AND 1 = 1          
  )          
  OR (          
  (@RequirementID IS NOT NULL          
  AND @RequirementID > 0)          
  AND EXISTS (SELECT          
    1          
   FROM RequirementAssignTxn RAT WITH (NOLOCK)          
   WHERE RAT.RequirementID = @RequirementID          
   AND RAT.RequirementID = VGAH.RequirementID)          
  )          
  )          
  AND VGAH.StatusID <> 10  AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND VGAH.DepartmentID = @DepartmentID)          
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))          
      AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND VGAH.CostCenterNumber = @CostCenterNumber) OR          
       ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1)) AND ((@LocationID IS NOT NULL          
                  AND VGAH.StateID IN          
                  (          
     SELECT CAST(Data AS INT)          
                    FROM dbo.Split(@LocationID, ',')          
                  )) OR (@LocationID IS NULL AND 1 = 1))          
          
 AND (    
    @SearchText = '"*"'    
    OR (    
        @SearchText <> '"*"' AND     
        (CONTAINS(RM.RequirementCode, @SearchText) OR CONTAINS(JTM.JobTitleText, @SearchText))    
    )    
)    
    
    --for filtrabl grid option          
    AND ((@Value='""' AND 1=1)          
     OR (@Value<>'""' AND @Condition=2 AND @ColumnName='JobTitleText' AND Contains(JTM.JobTitleText,@value))          
     OR (@Value<>'""' AND @Condition=2 AND @ColumnName='RequirementCode' AND Contains(Rm.RequirementCode ,@value))          
               
     OR (@Value<>'""' AND @Condition=1 AND @ColumnName='JobTitleText' AND JTM.JobTitleText=@value)          
     OR (@Value<>'""' AND @Condition=1 AND @ColumnName='RequirementCode' AND Rm.RequirementCode=@value)          
          
     OR (@Value<>'""' AND @Condition=10 AND @ColumnName='JobTitleText' AND JTM.JobTitleText<>@value)          
     OR (@Value<>'""' AND @Condition=10 AND @ColumnName='RequirementCode' AND Rm.RequirementCode<>@value)          
     )          
      )          
          
  SELECT *,COUNT(MultipleSelectionID) OVER () TotalCount FROM CTE          
  ORDER BY   CASE                    
      WHEN @OrderBy = 'JobTitleText' AND @SortBy = 0                    
                    THEN JobTitleText                    
                END ASC,                    
    CASE                    
                    WHEN @OrderBy = 'JobTitleText' AND @SortBy = 1                    
                    THEN JobTitleText                    
       END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'ClientName' AND @SortBy = 0                    
  THEN ClientName                    
                END ASC,                    
                CASE                    
                    WHEN @OrderBy = 'ClientName' AND @SortBy = 1                    
                    THEN ClientName                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'RequirementID' AND @SortBy = 1                    
                    THEN RequirementID                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'RequirementID' AND @SortBy = 0                    
                    THEN RequirementID                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'MultipleSelectionID'                    
                        AND @SortBy = 0                    
                    THEN MultipleSelectionID                    
                END ASC,                    
                CASE                    
                    WHEN @OrderBy = 'MultipleSelectionID' AND @SortBy = 1                    
                    THEN MultipleSelectionID                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'SubmittedBy' AND @SortBy = 0                    
                    THEN SubmittedBy                    
                END ASC,                    
                CASE                    
                    WHEN @OrderBy = 'SubmittedBy' AND @SortBy = 1                    
                    THEN SubmittedBy                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'ActionTakenDate' AND @SortBy = 0                    
                    THEN ActionTakenDate                    
                END ASC,                    
                CASE                    
                    WHEN @OrderBy = 'ActionTakenDate' AND @SortBy = 1                    
                    THEN ActionTakenDate                    
            END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'AccountManager' AND @SortBy = 0                    
                    THEN AccountManager                    
                END ASC,                    
                CASE                    
                    WHEN @OrderBy = 'AccountManager' AND @SortBy = 1                    
                    THEN AccountManager                    
                END DESC          
   Offset @firstRecord rows          
    FETCH NEXT @pageSize rows ONLY  option (recompile);          
  END          
  ELSE          
  BEGIN          
   ;WITH CTE AS (SELECT DISTINCT             
     CASE          
    WHEN @CompanyID = 1 OR          
     (@CompanyID <> 1 AND          
     VGAH.IsVisible = 1) THEN VGAH.ClientName         
    ELSE '--'          
   END ClientName          
     ,ISNULL(VGAH.ClientContactName, '--') AS VendorManager          
     ,ISNULL(VGAH.ContactNumber, '') AS ContactNumber          
     ,VGAH.RequirementCode          
     ,VGAH.ClientJobCode          
     ,ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), VGAH.Email) AS CandidateName          
     ,(SELECT          
     dbo.udf_GetCandidateNameForMasking          
     (          
     VGAH.CandidateID,          
     (          
     CASE          
      WHEN @UserID <> 0 THEN @UserID          
      ELSE 0          
     END          
     ),          
     (          
     CASE          
      WHEN @RequirementID <> 0 THEN @RequirementID          
      ELSE VGAH.RequirementID          
     END          
     )          
     ))          
   AS CandidateNm          
     ,VGAH.Email          
     ,VGAH.Home          
     ,VGAH.Mobile          
     ,VGAH.Fax          
     ,VGAH.Work          
     ,VGAH.WorkExt          
     ,VGAH.ActionName AS CurrentAction          
     ,VGAH.ActionTakenDate          
     ,ISNULL(VGAH.DisplayUserName, '--') AS SubmittedFor          
     ,SubmittedBy = VGAH.DisplayUserName          
     ,VGAH.CandidateID          
     ,VGAH.RequirementID          
     ,VGAH.JobTitleText          
     ,IRM.InterviewResultText          
     ,IReminder.ReminderSendDate          
     ,IM.InterviewID          
     ,RC.UserID AS RCID          
     ,ReqLocation.City + ', ' + ReqLocation.StateShortName AS Location          
     ,VGAH.SelectionID          
     ,VGAH.CompanyID AS CandidateCompanyID          
     ,(SELECT          
     DisplayUserName          
    FROM UserMaster WITH (NOLOCK)          
    WHERE UserID = VGAH.AccountManager)          
   AS AccountManager,          
     HiringManagers = STUFF(          
                                          (          
                                              SELECT CONCAT('; ', CHMM.ClientHiringManagerName)          
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)          
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID          
                                              WHERE VGAH.RequirementID = RHMT.RequirementID          
          FOR XML PATH('')          
                                          ), 1, 1, ''),          
                    HiringManagerLocations = STUFF(          
                                                  (          
                                                      SELECT CASE          
                                                                 WHEN EXISTS          
                                                      (          
                                                          SELECT 1          
                                                          FROM ClientHiringManagerMaster aCHMM WITH (NOLOCK)          
                                                               LEFT JOIN ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID          
                                                               LEFT JOIN AddressMaster aCHADM WITH (NOLOCK) ON aCHADM.AddressID = aCHMCT.AddressID          
                                                               LEFT JOIN ZIPCodeMaster aCHZM WITH (NOLOCK) ON aCHZM.ZIPCodeID = aCHADM.ZIPCodeID          
                                                               LEFT JOIN CityMaster aCHCM WITH (NOLOCK) ON aCHCM.CityID = aCHZM.CityID          
                                                               LEFT JOIN StateMaster aCHSM WITH (NOLOCK) ON aCHSM.StateID = aCHCM.StateID          
                                                          WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID          
                                                      )          
                                                                 THEN '; '+          
                                                      (          
                                                          SELECT TOP 1 ISNULL(NULLIF(CONCAT(CHCM.CityName,           
                CASE WHEN CHCM.CityName <> '' AND CHSM.StateShortName <> '' THEN ', ' ELSE '' END          
                , NULLIF(CONCAT(CHSM.StateShortName, ''), '')), ' '), '--')          
                                         FROM ClientHiringManagerMaster aCHMM WITH (NOLOCK)          
                                                               LEFT JOIN ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID          
           LEFT JOIN AddressMaster aCHADM WITH (NOLOCK) ON aCHADM.AddressID = aCHMCT.AddressID          
                        LEFT JOIN ZIPCodeMaster aCHZM WITH (NOLOCK) ON aCHZM.ZIPCodeID = aCHADM.ZIPCodeID          
                                                               LEFT JOIN CityMaster aCHCM WITH (NOLOCK) ON aCHCM.CityID = aCHZM.CityID          
                                                               LEFT JOIN StateMaster aCHSM WITH (NOLOCK) ON aCHSM.StateID = aCHCM.StateID          
                                                          WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID    
                                                      )          
     ELSE CONCAT('; ', '--')          
                                                             END          
                                                      FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)          
                                                           INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID          
                                                           LEFT JOIN ClientHiringManagerContactTxn CHMCT WITH (NOLOCK) ON CHMM.ClientHiringManagerID = CHMCT.ClientHiringManagerID          
                                                           LEFT JOIN AddressMaster CHADM WITH (NOLOCK) ON CHADM.AddressID = CHMCT.AddressID          
                                                           LEFT JOIN ZIPCodeMaster CHZM WITH (NOLOCK) ON CHZM.ZIPCodeID = CHADM.ZIPCodeID          
                                                           LEFT JOIN CityMaster CHCM WITH (NOLOCK) ON CHCM.CityID = CHZM.CityID          
                                                           LEFT JOIN StateMaster CHSM WITH (NOLOCK) ON CHSM.StateID = CHCM.StateID          
                                                      WHERE VGAH.RequirementID = RHMT.RequirementID          
                                                      FOR XML PATH('')          
                                                  ), 1, 1, ''),          
                    HiringManagerDepartments = STUFF(          
                                                    (          
                                                        SELECT CASE          
                                                                   WHEN EXISTS          
                                                        (          
                                                            SELECT 1          
                                                            FROM DepartmentMaster DM WITH (NOLOCK)          
                                                            WHERE DM.DepartmentID = CHMM.DepartmentID          
                                                        )          
                                  THEN '; '+          
                                                        (          
                                                            SELECT DM.DepartmentName          
                                                            FROM DepartmentMaster DM WITH (NOLOCK)          
                                                            WHERE DM.DepartmentID = CHMM.DepartmentID          
                                                        )          
                                                                   ELSE CONCAT('; ', '--')          
                                                               END          
                                                        FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)          
                                                             INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID          
 WHERE VGAH.RequirementID = RHMT.RequirementID          
                                                        FOR XML PATH('')          
                                                    ), 1, 1, '')          
     ,ID.TimeZoneId          
   --,FORMAT(IM.InterviewDateTime, 'MM/dd/yyyy') + ' ' + LOWER(FORMAT(CONVERT(DATETIME, CAST((SELECT TOP 1          
   --  ID.InterviewStartTime          
   -- FROM InterviewDetail ID WITH (NOLOCK)          
   -- WHERE ID.InterviewID = IM.InterviewID          
   -- ORDER BY ID.InterviewDetailID DESC)          
   --AS DATETIME)), 'hh:mm tt')) AS 'InterviewDateTime'  --Previous version          
     ,CASE          
    WHEN ID.InterviewDetailId IS NULL THEN FORMAT(IM.InterviewDateTime, 'MM/dd/yyyy') + ' ' + LOWER(FORMAT(CONVERT(DATETIME, CAST((SELECT TOP 1          
       ID.InterviewStartTime          
      FROM InterviewDetail ID WITH (NOLOCK)          
      WHERE ID.InterviewID = IM.InterviewID          
      ORDER BY ID.InterviewDetailID DESC)          
     AS DATETIME)), 'hh:mm tt'))          
    ELSE FORMAT((          
     CASE          
      WHEN ID.TimeZoneId = 15 OR          
       ID.TimeZoneId IS NULL THEN CONVERT(DATETIME, (CONVERT(NVARCHAR(10), ID.InterviewDateTime, 111) + ' ' + ID.InterviewStartTime))          
      ELSE [dbo].[UDF_ConvertLocalToLocalByTimezoneId](15, ID.TimeZoneId, CONVERT(DATETIME, (CONVERT(NVARCHAR(10), ID.InterviewDateTime, 111) + ' ' + ID.InterviewStartTime)))          
     END), 'MM/dd/yyyy HH:mm')          
   END AS 'InterviewDateTime'          
     ,ISNULL(TZ.Identifier, 'Eastern Standard Time') AS Identifier,          
     VGAH.MultipleSelectionID          
     ,DM.DepartmentName as JobDepartment, VGAH.CandidateCode        
  FROM [VW_GeneralisedAdminHeader] AS VGAH WITH (NOLOCK)          
   INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = VGAH.JobTitleID        
 INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = VGAH.RequirementID        
    LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=VGAH.SelectionID AND subMS.ActionTaken=3          
   INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK)          
   ON IT.MultipleSelectionID = VGAH.MultipleSelectionID          
     --INNER JOIN dbo.InterviewDetail AS ID WITH (NOLOCK) ON ID.InterviewID = IT.InterviewID          
   INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK)          
   ON IT.InterviewID = IM.InterviewID          
   INNER JOIN dbo.InterviewResultMaster AS IRM WITH (NOLOCK)          
   ON IRM.InterviewResultID = IM.InterviewResultID          
   LEFT OUTER JOIN (SELECT          
    MAX(ReminderSendDate) AS ReminderSendDate          
      ,IR.InterviewID          
   FROM InterviewReminder IR WITH (NOLOCK)          
   GROUP BY IR.InterviewID) AS IReminder          
   ON IReminder.InterviewID = IM.InterviewID          
   LEFT JOIN UserMaster RC WITH (NOLOCK) ON RC.UserID = VGAH.ResourceCoordinator          
            LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID          
   LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID= VGAH.DepartmentID             
   OUTER APPLY (SELECT TOP 1    *          
   FROM InterviewDetail WITH (NOLOCK)          
   WHERE InterviewID = IM.InterviewID          
   ORDER BY InterviewDetailID DESC) ID          
   LEFT OUTER JOIN Timezone TZ WITH (NOLOCK) ON ID.TimeZoneId = TZ.ID          
  WHERE (VGAH.ActionTaken = 5) --AND VGAH.ActionID = 5          
  --AND (VGAH.ActionTaken NOT IN (8, 9, 10))          
  --BRIJESH CAB 10215          
  --AND ((@ActionID = 31 AND CAST(VGAH.ActionTakenDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, VGAH.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, VGAH.ActionTakenDate) AS DATE))          
  --OR          
  --(@ActionID = 32 AND CAST(IM.InterviewDateTime AS DATE) BETWEEN CAST(ISNULL(@StartDate, IM.InterviewDateTime) AS DATE) AND CAST(ISNULL(@EndDate, IM.InterviewDateTime) AS DATE)          
  -- ))          
  AND CAST(VGAH.ActionTakenDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, VGAH.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, VGAH.ActionTakenDate) AS DATE)          
  --AND ((@LocationID = 1 AND 1 = 1) OR (@LocationID <> 1 AND EXISTS (SELECT 1 FROM LocationMaster where LocationID = um.LocationID and LocationID = @LocationID )))          
  AND ((@PfizerID=@ClientID AND VGAH.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))  
   and (((@ClientID is not null and @ClientID <> 0 ) and VGAH.ClientID = @ClientID )                  
       OR          
      ((@ClientID is null or @ClientID = 0) and 1=1))          
  AND (          
  (          
  (@RequirementID IS NULL          
  OR @RequirementID = 0)          
  AND 1 = 1          
  )          
  OR (          
  (@RequirementID IS NOT NULL         
  AND @RequirementID > 0)          
  AND EXISTS (SELECT          
    1          
   FROM RequirementAssignTxn RAT WITH (NOLOCK)          
   WHERE RAT.RequirementID = @RequirementID          
   AND RAT.RequirementID = VGAH.RequirementID)          
  )          
  )          
  AND VGAH.StatusID <> 10  AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND VGAH.DepartmentID = @DepartmentID)          
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))          
      AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND VGAH.CostCenterNumber = @CostCenterNumber) OR          
       ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1)) AND ((@LocationID IS NOT NULL          
                  AND VGAH.StateID IN          
                  (          
     SELECT CAST(Data AS INT)          
                    FROM dbo.Split(@LocationID, ',')          
                  )) OR (@LocationID IS NULL AND 1 = 1))           
        
 AND (    
    @SearchText = '"*"'    
    OR (    
        @SearchText <> '"*"' AND     
        (CONTAINS(RM.RequirementCode, @SearchText) OR CONTAINS(JTM.JobTitleText, @SearchText))    
    )    
)    
    
    --for filtrabl grid option          
    AND ((@Value='""' AND 1=1)          
     OR (@Value<>'""' AND @Condition=2 AND @ColumnName='JobTitleText' AND Contains(JTM.JobTitleText,@value))          
     OR (@Value<>'""' AND @Condition=2 AND @ColumnName='RequirementCode' AND Contains(Rm.RequirementCode ,@value))          
               
     OR (@Value<>'""' AND @Condition=1 AND @ColumnName='JobTitleText' AND JTM.JobTitleText=@value)          
     OR (@Value<>'""' AND @Condition=1 AND @ColumnName='RequirementCode' AND Rm.RequirementCode=@value)          
          
     OR (@Value<>'""' AND @Condition=10 AND @ColumnName='JobTitleText' AND JTM.JobTitleText<>@value)          
     OR (@Value<>'""' AND @Condition=10 AND @ColumnName='RequirementCode' AND Rm.RequirementCode<>@value)          
     )          
      )          
          
  SELECT *,COUNT(MultipleSelectionID) OVER () TotalCount FROM CTE          
  ORDER BY   CASE                    
      WHEN @OrderBy = 'JobTitleText' AND @SortBy = 0                    
                    THEN JobTitleText                    
                END ASC,                    
    CASE                    
                    WHEN @OrderBy = 'JobTitleText' AND @SortBy = 1                    
               THEN JobTitleText                    
       END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'ClientName' AND @SortBy = 0                    
  THEN ClientName                    
                END ASC,                    
                CASE                    
                    WHEN @OrderBy = 'ClientName' AND @SortBy = 1                    
                    THEN ClientName                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'RequirementID' AND @SortBy = 1                    
                    THEN RequirementID                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'RequirementID' AND @SortBy = 0                    
                    THEN RequirementID                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'MultipleSelectionID'                    
                        AND @SortBy = 0                    
                    THEN MultipleSelectionID                    
                END ASC,                    
                CASE                    
                    WHEN @OrderBy = 'MultipleSelectionID' AND @SortBy = 1                    
                    THEN MultipleSelectionID                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'SubmittedBy' AND @SortBy = 0                    
                    THEN SubmittedBy                    
                END ASC,                    
                CASE                    
                    WHEN @OrderBy = 'SubmittedBy' AND @SortBy = 1                    
                    THEN SubmittedBy                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'ActionTakenDate' AND @SortBy = 0                    
                    THEN ActionTakenDate                    
                END ASC,                    
                CASE                    
                    WHEN @OrderBy = 'ActionTakenDate' AND @SortBy = 1                    
                    THEN ActionTakenDate                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'AccountManager' AND @SortBy = 0                    
                    THEN AccountManager                    
                END ASC,                    
                CASE                    
                    WHEN @OrderBy = 'AccountManager' AND @SortBy = 1                    
                    THEN AccountManager                    
                END DESC          
   Offset @firstRecord rows          
    FETCH NEXT @pageSize rows ONLY  option (recompile);          
  END           
          
  SET NOCOUNT OFF;          
 END TRY          
 BEGIN CATCH          
  EXEC uspErrorHandling;          
 END CATCH;          
END;

GO

