


CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Interview]                  
/*    
============================================================================================  
 Author       : Ravisha   
 Created On   : 29-APR-2025    
 Description  : AdminHeader - AdminHeader interview details    
============================================================================================  
  
 Change History:  
 -------------------------------------------------------------------------------------------  
 | SrNo | UpdatedDate | UpdatedBy     | Description                                         |  
 |------|-------------|---------------|-----------------------------------------------------|  
 | 1    | 06-Jun-2025 | Brijesh       | Replaced StatusID <> 7 with 10 (Pipeline)                     |  
 | 2    | 06-Aug-2025 | Haresh Kyada  | Added Pfizer ClientID-based conditional logic       |  
 Pfizer ClientID Logic:  
   1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.  
   2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).  
   3. Else (for other clients), allow all (1 = 1).  
   4. Ensure RM.ClientID = @ClientID always.  
 =========================================================
 */  
@PageNo        INT         = 1,                  
@PageSize      INT         = 10,                  
@ActionID      INT         = 0,                  
@StartDate     DATETIME    = NULL, --'2017-06-01'                  
@EndDate       DATETIME    = NULL, --'2017-06-01'                  
@LocationID    VARCHAR(1000) = '0',                  
@OrderBy       VARCHAR(50) = 'MultipleSelectionID',                  
@SortBy        VARCHAR(5)  = 'DESC',                  
@CompanyID     INT         = 1,                  
@ClientID      INT         = 0,                  
@RequirementID INT         = 0,                  
@IsPriority    INT         = 0,                  
@DepartmentID   INT   = 0,                  
@CostCenterNumber  VARCHAR(100) = NULL,        
@SearchText VARCHAR(150)='""' ,         
@FilterText VARCHAR(250)=NULL         
AS                  
BEGIN                  
    BEGIN TRY                  
        SET NOCOUNT ON;          
    --      DECLARE @PfizerID INT=0    
    --select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1;  
	
   DECLARE @tblCondition as table(id int,data varchar(50))          
    DECLARE @Condition INT,@ColumnName varchar(50),@Value varchar(50)          
          
    INSERT INTO @tblCondition (ID,data)          
    SELECT id,data FROM dbo.split(@FilterText,'_')           
            
    SELECT @Condition=data FROM @tblCondition WHERE Id=2          
    SELECT @ColumnName=data FROM @tblCondition  WHERE Id=1          
    SELECT @Value=data FROM @tblCondition  WHERE Id=3          
              
    IF (@SearchText is null)          
     BEGIN          
   SET @SearchText='""'          
     END          
    IF(@Value IS NULL)          
     BEGIN          
   SET @Value='""'          
     END          
    ELSE          
     BEGIN          
   SET @Value='"'+@value+'"'          
     END         
             
        IF @PageSize IS NULL                  
            BEGIN                  
                SET @PageSize = 10;                  
            END;                  
        -- Added this condition to handle the retrieval of up to 1000 rows                   
        IF @PageSize = 0                  
            BEGIN                  
                SET @PageSize = 10000;                  
            END;                  
        -- End                   
        DECLARE @firstRecord INT;                  
        SET @firstRecord = (@pageNo - 1) * @pageSize;                  
                  
        IF @ActionID = 0 OR @ActionID IS NULL OR @ActionID = 5            
  BEGIN            
  SET @ActionID = 31;            
  END            
                  
       
  
        ;WITH CTE AS (SELECT DISTINCT               
     CASE            
    WHEN @CompanyID = 1 OR            
     (@CompanyID <> 1 AND            
     VGAH.IsVisible = 1) THEN VGAH.ClientName            
    ELSE '--'            
   END ClientName            
     ,ISNULL(VGAH.VendorManager, '--') AS VendorManager            
     ,ISNULL(VGAH.ContactNumber, '') AS ContactNumber            
     ,VGAH.RequirementCode            
     ,VGAH.ClientJobCode            
     ,VGAH.CandidateName            
     ,VGAH.Email            
     ,VGAH.Home            
     ,VGAH.Mobile            
     ,VGAH.Fax            
     ,VGAH.Work            
     ,VGAH.WorkExt            
     ,VGAH.CurrentAction          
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
     VGAH.HiringManagers,            
      VGAH.HiringManagerLocations,            
      VGAH.HiringManagerDepartments           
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
     ,DM.DepartmentName as JobDepartment, VGAH.CandidateCode ,        
  Rloc.BaseAddress AS RequirementLocation        
  FROM [VW_SC_GeneralisedAdminHeader] AS VGAH WITH (NOLOCK)        
  LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = VGAH.RequirementID         
  LEFT JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON ReqLocation.AddressID = RLoc.AddressID        
            LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=VGAH.SelectionID AND subMS.ActionTaken=3         
  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON VGAH.RequirementID = RM.RequirementID          
      INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID        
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
   LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID= VGAH.DepartmentID               
   OUTER APPLY (SELECT TOP 1    *            
   FROM InterviewDetail WITH (NOLOCK)            
   WHERE InterviewID = IM.InterviewID            
   ORDER BY InterviewDetailID DESC) ID            
   LEFT OUTER JOIN Timezone TZ WITH (NOLOCK) ON ID.TimeZoneId = TZ.ID            
  WHERE (VGAH.ActionTaken = 5) AND VGAH.ActionID = 5            
  AND (VGAH.ActionTaken NOT IN (8, 9, 10))            
  --BRIJESH CAB 10215            
  AND (((@StartDate IS NOT NULL AND @EndDate IS NOT NULL) AND (CAST(VGAH.ActionTakenDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, VGAH.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, VGAH.ActionTakenDate) AS DATE)))      
  OR ((@StartDate IS NULL AND @EndDate IS NULL) AND 1 = 1))      
        
  	AND RM.CompanyID = @CompanyID                              
        and  VGAH.ClientID = @ClientID    
  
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
  AND ((@SearchText='""' AND 1=1)          
      OR (@SearchText<>'""' AND Contains(RM.RequirementCode,@SearchText) OR Contains(JTM.JobTitleText,@SearchText)))          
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
            
   SELECT COUNT(0) OVER() AS TotalCount,* FROM CTE          
    ORDER BY   CASE           
    WHEN @OrderBy = 'RequirementCode'          
     AND @SortBy = 0          
     THEN RequirementCode          
    END ASC          
   ,CASE           
    WHEN @OrderBy = 'RequirementCode'          
     AND @SortBy = 1          
     THEN RequirementCode          
    END DESC           
    ,CASE           
    WHEN @OrderBy = 'ClientJobCode'          
     AND @SortBy = 0          
     THEN ClientJobCode          
    END ASC          
   ,CASE           
    WHEN @OrderBy = 'ClientJobCode'          
     AND @SortBy = 1          
     THEN ClientJobCode          
    END DESC           
              
   ,CASE           
    WHEN @OrderBy = 'JobTitleText'          
     AND @SortBy = 0          
     THEN JobTitleText          
    END ASC          
   ,CASE           
    WHEN @OrderBy = 'JobTitleText'          
     AND @SortBy = 1          
     THEN JobTitleText          
    END DESC           
          
   ,CASE           
    WHEN @OrderBy = 'Location'          
     AND @SortBy = 0          
     THEN RequirementLocation          
    END ASC          
   ,CASE           
    WHEN @OrderBy = 'Location'          
     AND @SortBy = 1          
     THEN RequirementLocation          
    END DESC           
   ,CASE           
    WHEN @OrderBy = 'HiringManagers'          
     AND @SortBy = 0          
     THEN HiringManagers          
    END ASC          
   ,CASE           
    WHEN @OrderBy = 'HiringManagers'          
     AND @SortBy = 1          
     THEN HiringManagers          
    END DESC           
   ,CASE           
    WHEN @OrderBy = 'HiringManagerDepartments'          
     AND @SortBy = 0          
     THEN HiringManagerDepartments          
    END ASC          
   ,CASE           
    WHEN @OrderBy = 'HiringManagerDepartments'          
     AND @SortBy = 1          
     THEN HiringManagerDepartments          
    END DESC           
   ,CASE           
    WHEN @OrderBy = 'HiringManagerLocations'          
     AND @SortBy = 0          
     THEN HiringManagerLocations          
    END ASC          
   ,CASE           
    WHEN @OrderBy = 'HiringManagerLocations'          
     AND @SortBy = 1          
     THEN HiringManagerLocations          
    END DESC           
   ,CASE           
    WHEN @OrderBy = 'ContactNumber'          
     AND @SortBy = 0          
     THEN ContactNumber    
    END ASC          
   ,CASE           
    WHEN @OrderBy = 'ContactNumber'          
     AND @SortBy = 1          
     THEN ContactNumber          
    END DESC          
   ,CASE           
    WHEN @OrderBy = 'ActionTakenDate'          
     AND @SortBy = 0          
     THEN ActionTakenDate          
    END ASC          
   ,CASE           
    WHEN @OrderBy = 'ActionTakenDate'          
     AND @SortBy = 1          
     THEN ActionTakenDate          
    END DESC          
   ,CASE           
WHEN @OrderBy = 'CurrentAction'          
     AND @SortBy = 0          
     THEN CurrentAction          
    END ASC          
   ,CASE           
    WHEN @OrderBy = 'CurrentAction'          
     AND @SortBy = 1          
     THEN CurrentAction          
    END DESC          
   --,CASE           
   -- WHEN @OrderBy = 'SubmissionStatus'          
   --  AND @SortBy = 0          
   --  THEN SubmissionStatus          
   -- END ASC          
   --,CASE           
   -- WHEN @OrderBy = 'SubmissionStatus'          
   --  AND @SortBy = 1          
   --  THEN SubmissionStatus          
   -- END DESC          
   ,CASE           
    WHEN @OrderBy = 'AccountManager'          
     AND @SortBy = 0          
     THEN AccountManager          
    END ASC          
   ,CASE           
    WHEN @OrderBy = 'AccountManager'          
     AND @SortBy = 1          
     THEN AccountManager          
    END DESC          
   Offset @firstRecord rows          
   FETCH NEXT @pageSize rows ONLY                  
        SET NOCOUNT OFF;                  
    END TRY                  
    BEGIN CATCH                  
        EXEC uspErrorHandling;                  
    END CATCH;                  
END;

GO

