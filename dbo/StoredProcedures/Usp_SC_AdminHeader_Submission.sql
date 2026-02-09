


               
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Submission]                  
/*    
============================================================================================  
 Author       : Haresh Kyada    
 Created On   : 23-Feb-2025    
 Description  : Get the all submitted candidtaes
============================================================================================  
 Change History:  
 -------------------------------------------------------------------------------------------  
 | SrNo | UpdatedDate | UpdatedBy     | Description                                         |  
 |------|-------------|---------------|-----------------------------------------------------|  
 | 1    | 06-Jun-2025 | Brijesh       |  Replaced StatusID <> 7 with 10 (Pipeline)                |  
 | 3   | 06-Aug-2025 | Haresh Kyada  | Added Pfizer ClientID-based conditional logic       |  
 Pfizer ClientID Logic:  
   1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.  
   2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).  
   3. Else (for other clients), allow all (1 = 1).  
   4. Ensure RM.ClientID = @ClientID always. 
           
*/      

--DECLARE              
@PageNo        INT         = 1,                  
@PageSize      INT         = 10,                  
@StartDate     DATETIME    = NULL, --'2017-06-01'                  
@EndDate       DATETIME    = NULL, --'2017-06-01'                  
@LocationID    VARCHAR(1000) = '1',                  
@OrderBy       VARCHAR(50) = 'MultipleSelectionID',                  
@SortBy        BIT  = 0,                  
@CompanyID     INT         = 0,                  
@ClientID      INT         = 0,                  
@RequirementID INT         = 0,                  
@IsPriority    INT         = 0,                   
@DepartmentID   INT   = 0,                  
@CostCenterNumber  VARCHAR(100) = NULL ,              
@SearchText VARCHAR(150)='""' ,                 
@FilterText VARCHAR(250)=NULL               
AS                  
BEGIN                  
    BEGIN TRY                  
        SET NOCOUNT ON;                  
    --    DECLARE @PfizerID INT=0    
    --select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1;  
	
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
               
                      
                  
        ;WITH CTE AS (SELECT DISTINCT                  
            CASE                  
                WHEN @CompanyID = 1                  
                        OR (@CompanyID <> 1                  
                            AND VGAH.IsVisible = 1)                  
                THEN VGAH.ClientName                  
                ELSE '--'                  
            END ClientName,                  
            ISNULL(VGAH.VendorManager, '') AS VendorManager,                  
            ISNULL(VGAH.ContactNumber, '') AS ContactNumber,                  
            VGAH.RequirementCode,                  
            VGAH.ClientJobCode,                  
            ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), VGAH.Email) AS CandidateName,                  
            VGAH.Email,                  
            VGAH.Home,                  
            VGAH.Mobile,                  
            VGAH.Fax,                  
            VGAH.Work,                  
            VGAH.WorkExt,                  
            VGAH.CurrentAction,                  
            SU.SubmissionDate AS 'ActionTakenDate',                  
            ISNULL(RC.DisplayUserName, '--') AS SubmittedFor,                  
            VGAH.DisplayUserName AS SubmittedBy,                  
            VGAH.CandidateID,                  
            VGAH.RequirementID,                  
            VGAH.JobTitleText,                  
            SubmissionStatus =                   
            (                  
                CASE                  
                    WHEN sm.SubmissionStatus = 1                  
                    THEN 'Pending'                  
                    ELSE 'Submit'                  
                END                  
            ),                  
            ReqLocation.City+', '+ReqLocation.StateShortName AS Location,                  
            VGAH.CompanyID AS CandidateCompanyID,                  
            HiringManagers,                  
            HiringManagerLocations,                  
            HiringManagerDepartments,                  
            (                  
                SELECT DisplayUserName                  
                FROM UserMaster WITH (NOLOCK)                  
                WHERE UserID = VGAH.AccountManager                  
            ) AS AccountManager,                  
   VGAH.MultipleSelectionID,                  
   VGAH.DisplayUserName                  
   ,DM.DepartmentName as JobDepartment, VGAH.CandidateCode                
            FROM [VW_SC_GeneralisedAdminHeader] AS VGAH WITH (NOLOCK)                 
     INNER JOIN RequirementMaster RM WITH (NOLOCK) ON VGAH.RequirementID = RM.RequirementID                  
    INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID               
          LEFT JOIN UserMaster RC WITH (NOLOCK) ON RC.UserID = VGAH.ResourceCoordinator                  
                   INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = VGAH.MultipleSelectionID                  
                   INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID                   
       LEFT JOIN dbo.SubmissionByUser AS SU WITH (NOLOCK) ON SU.submissionId = SM.SubmissionID  
          LEFT OUTER JOIN dbo.vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID        
    LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID= VGAH.DepartmentID                               
    LEFT OUTER JOIN                  
                (                  
                    SELECT RequirementID,                  
                        MAX(PriorityDateFrom) AS PriorityDateFrom,                  
                        IsPriority                  
                    FROM RequirementPriorityStartDate WITH (NOLOCK)                  
                    WHERE IsPriority = 1                  
                    GROUP BY RequirementID,                  
                            IsPriority                  
                ) ReqPriorSort ON ReqPriorSort.RequirementID = VGAH.RequirementID                  
    WHERE VGAH.ActionID = 3                  
                AND SM.SubmissionStatus = 2                  
                --AND SS.ActionID Not IN (8,9,10)                  
                AND VGAH.ActionTaken = 3                  
                AND CAST(VGAH.ActionTakenDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, VGAH.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, VGAH.ActionTakenDate) AS DATE)                        
                --AND ((@LocationID = 1 AND 1 = 1) OR (@LocationID <> 1 AND EXISTS (SELECT 1 FROM LocationMaster where LocationID = um.LocationID and LocationID = @LocationID )))                  
                AND ((@IsPriority = 1                  
                        AND ReqPriorSort.RequirementID = VGAH.RequirementID)                  
                    OR (@IsPriority = 0                  
                        AND 1 = 1))                  
					AND RM.CompanyID = @CompanyID                              
					 and  VGAH.ClientID = @ClientID   
			
                AND (((@RequirementID IS NULL                  
                        OR @RequirementID = 0)                  
                        AND 1 = 1)                  
                    OR ((@RequirementID IS NOT NULL                  
                            AND @RequirementID > 0)                  
                        AND EXISTS                  
                        (                  
                            SELECT 1                  
                            FROM RequirementAssignTxn RAT WITH (NOLOCK)                  
                            WHERE RAT.RequirementID = @RequirementID                  
                                    AND rat.RequirementID = VGAH.RequirementID                  
                        )))                  
                AND VGAH.StatusID <> 10 AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND VGAH.DepartmentID = @DepartmentID)                  
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))                  
      AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND VGAH.CostCenterNumber = @CostCenterNumber) OR                  
       ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))  AND ((@LocationID IS NOT NULL                  
                  AND ReqLocation.StateID IN                  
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
                  
   SELECT *,COUNT(MultipleSelectionID) OVER() TotalCount FROM CTE                              
            ORDER BY                   
                CASE                  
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
                    THEN DisplayUserName                  
                END ASC,                  
                CASE                  
                    WHEN @OrderBy = 'SubmittedBy' AND @SortBy = 1                  
                    THEN DisplayUserName                  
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
                                   
             OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY                
             OPTION(RECOMPILE);                    
        SET NOCOUNT OFF;                  
    END TRY                  
    BEGIN CATCH                  
        EXEC uspErrorHandling;                  
    END CATCH;                  
END;

GO

