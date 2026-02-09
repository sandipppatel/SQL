   
        
            
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_SubmissionList]            
/*============================================================          
Author      : Ravisha            
Created On  : 17/05/2024            
Description : AdminHeader Submission details.            
============================================================*/  
  
/*----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
| SrNo | UpdatedDate | UpdatedBy     | Description                                              |  
|------|-------------|---------------|----------------------------------------------------------|  
| 1    | 06/06/2025  | Brijesh       | Pfizer dashboard issue resolved                          |  
| 2    | 06/08/2025  | Haresh Kyada  | Added Pfizer ClientID-based conditional filter logic     |  
----------------------------------------------------------------------------------------------------*/  
  
/*============================================================================================  
Pfizer ClientID Logic:  
1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.  
2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).  
3. Else (for other clients), allow all (1 = 1).  
4. Ensure RM.ClientID = @ClientID always.  
============================================================================================*/   
-- DECLARE          
@PageNo        INT         = 1,            
@PageSize      INT         = 10,            
@StartDate     DATETIME    = NULL,           
@EndDate       DATETIME    = NULL  ,          
@LocationID    VARCHAR(1000) = '0',            
@OrderBy       VARCHAR(50) = 'MultipleSelectionID',            
@SortBy        VARCHAR(5)  = 'DESC',            
@CompanyID     INT         = 0,            
@ClientID      INT         = 0,            
@RequirementID INT         = 0,            
@DepartmentID   INT   = 0,            
@CostCenterNumber  VARCHAR(100) = NULL,                
@SearchText VARCHAR(150)='""'                
,@FilterText VARCHAR(250)=NULL            
AS            
BEGIN            
    BEGIN TRY            
        SET NOCOUNT ON;            
        IF @PageSize IS NULL            
            BEGIN            
                SET @PageSize = 10;            
            END;    
    DECLARE @PfizerID INT=0  
    select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1  
  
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
          
       IF @LocationID = 'null'            
                OR @LocationID = '0'            
                OR @LocationID = ''            
                OR @LocationID = '1'            
                 BEGIN            
                     SET @LocationID = NULL;            
                 END;            
        
        ;WITH CTE AS (SELECT DISTINCT            
            CASE            
                WHEN @CompanyID = 1            
                        OR (@CompanyID <> 1            
                            AND VGAH.IsVisible = 1)            
                THEN VGAH.ClientName            
                ELSE '--'            
            END ClientName,            
            ISNULL(VGAH.ClientContactName, '') AS VendorManager,            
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
         VGAH.ActionName AS CurrentAction,            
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
            HiringManagers = STUFF            
            (            
                (            
                    SELECT CONCAT('; ', CHMM.ClientHiringManagerName)            
                    FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)            
                        INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID            
                    WHERE VGAH.RequirementID = RHMT.RequirementID            
                    FOR XML PATH('')            
                )            
                , 1, 1, ''            
            ),            
            HiringManagerLocations = STUFF            
            (            
                (            
                    SELECT             
                        CASE            
                            WHEN EXISTS            
                            (            
                                SELECT TOP 1 1            
                                FROM ClientHiringManagerMaster aCHMM WITH (NOLOCK)            
                                    LEFT JOIN ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID            
                                    LEFT JOIN AddressMaster aCHADM WITH (NOLOCK) ON aCHADM.AddressID = aCHMCT.AddressID            
                                    LEFT JOIN ZIPCodeMaster aCHZM WITH (NOLOCK) ON aCHZM.ZIPCodeID = aCHADM.ZIPCodeID            
                                    LEFT JOIN CityMaster aCHCM WITH (NOLOCK) ON aCHCM.CityID = aCHZM.CityID            
                                  LEFT JOIN StateMaster aCHSM WITH (NOLOCK) ON aCHSM.StateID = aCHCM.StateID            
                                WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID            
)      
                            THEN '; ' +            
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
                )            
                , 1, 1, ''            
            ),            
            HiringManagerDepartments = STUFF            
            (            
                (            
                    SELECT             
                        CASE            
                            WHEN EXISTS            
                            (            
                                SELECT TOP 1 1            
                                FROM DepartmentMaster DM WITH (NOLOCK)            
                                WHERE DM.DepartmentID = CHMM.DepartmentID            
                            )            
                            THEN '; ' +             
                            (            
                                SELECT TOP 1 DM.DepartmentName            
                                FROM DepartmentMaster DM WITH (NOLOCK)            
                                WHERE DM.DepartmentID = CHMM.DepartmentID            
                            )            
                            ELSE CONCAT('; ', '--')            
                        END            
                    FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)            
                        INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID            
                    WHERE VGAH.RequirementID = RHMT.RequirementID            
                    FOR XML PATH('')            
                )            
                , 1, 1, ''            
            ),            
            (            
                SELECT DisplayUserName            
                FROM UserMaster WITH (NOLOCK)            
      WHERE UserID = VGAH.AccountManager            
            ) AS AccountManager,            
   VGAH.MultipleSelectionID,            
   VGAH.DisplayUserName            
   ,DM.DepartmentName as JobDepartment, VGAH.CandidateCode          
            FROM [VW_GeneralisedAdminHeader] AS VGAH WITH (NOLOCK)            
          LEFT JOIN UserMaster RC WITH (NOLOCK) ON RC.UserID = VGAH.ResourceCoordinator            
          INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = VGAH.RequirementID            
          INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = VGAH.JobTitleID            
                   INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = VGAH.MultipleSelectionID            
                   INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID             
       LEFT JOIN dbo.SubmissionByUser AS SU WITH (NOLOCK) ON SU.submissionId = SM.SubmissionID      
         LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID          
    
          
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
    WHERE VGAH.ActionTaken = 3            
                AND SM.SubmissionStatus = 2            
                AND VGAH.ActionTaken = 3            
                AND CAST(VGAH.ActionTakenDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, VGAH.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, VGAH.ActionTakenDate) AS DATE)                  
                AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                               
    and  RM.ClientID = @ClientID                 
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
            
   SELECT *,COUNT(MultipleSelectionID) OVER() TotalCount FROM CTE                        
            ORDER BY             
                CASE            
      WHEN @OrderBy = 'JobTitleText' AND @SortBy = 'ASC'            
                    THEN JobTitleText            
                END ASC,            
                CASE            
                    WHEN @OrderBy = 'JobTitleText' AND @SortBy = 'DESC'            
                    THEN JobTitleText            
                END DESC,            
                CASE            
                    WHEN @OrderBy = 'ClientName' AND @SortBy = 'ASC'            
  THEN ClientName            
                END ASC,            
                CASE            
                    WHEN @OrderBy = 'ClientName' AND @SortBy = 'DESC'            
                    THEN ClientName            
              END DESC,            
                CASE            
                    WHEN @OrderBy = 'RequirementID' AND @SortBy = 'DESC'            
                    THEN RequirementID            
                END DESC,            
                CASE            
                    WHEN @OrderBy = 'RequirementID' AND @SortBy = 'ASC'            
                    THEN RequirementID            
                END DESC,            
                CASE            
                    WHEN @OrderBy = 'MultipleSelectionID'            
                        AND @SortBy = 'ASC'            
                    THEN MultipleSelectionID            
                END ASC,            
                CASE            
                    WHEN @OrderBy = 'MultipleSelectionID' AND @SortBy = 'DESC'            
                    THEN MultipleSelectionID            
                END DESC,            
                CASE            
                    WHEN @OrderBy = 'SubmittedBy' AND @SortBy = 'ASC'            
                    THEN DisplayUserName            
                END ASC,            
                CASE            
                    WHEN @OrderBy = 'SubmittedBy' AND @SortBy = 'DESC'            
                    THEN DisplayUserName            
                END DESC,            
                CASE            
                    WHEN @OrderBy = 'ActionTakenDate' AND @SortBy = 'ASC'            
                    THEN ActionTakenDate            
                END ASC,            
                CASE            
                    WHEN @OrderBy = 'ActionTakenDate' AND @SortBy = 'DESC'            
                    THEN ActionTakenDate            
              END DESC,            
                CASE            
                    WHEN @OrderBy = 'AccountManager' AND @SortBy = 'ASC'            
                    THEN AccountManager            
                END ASC,            
                CASE            
                    WHEN @OrderBy = 'AccountManager' AND @SortBy = 'DESC'            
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

