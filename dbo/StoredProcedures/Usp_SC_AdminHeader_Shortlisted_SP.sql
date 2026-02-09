  
    
        
        
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Shortlisted_SP]        
/*        
============================================================================================          
Author      : Ravisha        
Created On  : 01 July 2024        
Description : Get detail of Admin Header          
Parameters  : Exec [Usp_SC_AdminHeader_Shortlisted_SP] 1,NULL,NULL,NULL,1,1095,0,NULL,NULL,NULL, 'JPMC-0001'          
----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
| SrNo | UpdatedDate | UpdatedBy     | Description                                              |  
|------|-------------|---------------|----------------------------------------------------------|  
| 1    | 06/08/2025  | Haresh Kyada  | Added Pfizer ClientID-based conditional filter logic     |  
Pfizer ClientID Logic:  
1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.  
2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).  
3. Else (for other clients), allow all (1 = 1).  
4. Ensure RM.ClientID = @ClientID always.  
============================================================================================*/  
       
 -- Add the parameters for the stored procedure here        
@PageNo         INT      = 1,        
@PageSize       INT      = 50,        
@ActionID       INT      = 4,        
@StartDate      DATETIME = NULL,        
@EndDate        DATETIME = NULL,        
@LocationID     VARCHAR(100)      = '1',        
@CompanyID      INT      = 0,        
@ClientID       INT      = 0,        
@RequirementID  INT      = 0,         
@DepartmentID  INT   = 0,        
@CostCenterNumber VARCHAR(100) = NULL,        
@LocationName   VARCHAR(1000) = NULL,        
@RequirementCode   VARCHAR(100) = NULL,      
@SearchText VARCHAR(150)='""' ,                 
@FilterText VARCHAR(250)=NULL  ,      
@OrderBy       VARCHAR(50) = 'MultipleSelectionID',                  
@SortBy        BIT  = 0      
AS        
 BEGIN        
         BEGIN TRY        
             SET NOCOUNT ON;        
             IF @PageSize IS NULL        
                 BEGIN        
                     SET @PageSize = 50;        
                 END;        
             DECLARE @firstRecord INT;        
             SET @firstRecord = (@pageNo - 1) * @pageSize;        
             IF @LocationID = 'null'        
                OR @LocationID = '0'        
                OR @LocationID = ''        
                OR @LocationID = '1'        
                 BEGIN        
                     SET @LocationID = NULL;        
                 END;        
     set @CompanyID = 1;    
    
   DECLARE @tblCondition as table(id int,data varchar(50))                  
    DECLARE @Condition INT,@ColumnName varchar(50),@Value varchar(50)                  
                  
    INSERT INTO @tblCondition (ID,data)                  
    SELECT id,data FROM dbo.split(@FilterText,'_')         
    SELECT @Condition=data FROM @tblCondition WHERE Id=2                  
    SELECT @ColumnName=data FROM @tblCondition  WHERE Id=1                  
    SELECT @Value=data FROM @tblCondition  WHERE Id=3                  
                      
     IF (@SearchText IS NULL OR LTRIM(RTRIM(@SearchText)) = '')  
BEGIN  
    SET @SearchText = '""'  
END  
ELSE  
BEGIN  
    SET @SearchText = '"' + @SearchText + '"'  
END                   
    IF(@Value IS NULL)                  
     BEGIN                  
   SET @Value='""'                  
     END                  
    ELSE                  
     BEGIN                  
   SET @Value='"'+@value+'"'                  
     END                
      
       
    DECLARE @ClientIDs VARCHAR(1000) = NULL, @CID INT = 0        
        
    IF @ClientID > 0        
    BEGIN             
     select @CID = ISNULL(ClientID,-1) from ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID        
    END        
    ELSE         
    BEGIN        
     SELECT @ClientIDs = STUFF((SELECT ',' + CAST(CMSP.ClientID as VARCHAR)        
          FROM clientAtsTxn CMSP WITH(NOLOCK)        
          INNER JOIN ClientMaster CM WITH(NOLOCK) ON CMSP.ClientID = CM.ClientID        
          GROUP BY CMSP.ClientID        
          FOR XML PATH(''), TYPE).value('text()[1]','NVARCHAR(max)'), 1, LEN(','), '')        
    END        
        
   DECLARE @tmpLocation TABLE(LocationID INT);        
             IF(@LocationName IS NOT NULL AND @LocationName <> '')        
                 BEGIN        
                     INSERT INTO @tmpLocation(LocationID)        
                            SELECT DISTINCT CM.CityID        
                            FROM CityMaster CM WITH(NOLOCK)         
       INNER JOIN STATEMASTER SM WITH (NOLOCK) ON SM.StateID = CM.StateID        
        INNER JOIN CountryMaster COM WITH (NOLOCK) ON SM.StateID = COM.CountryID        
       WHERE CONCAT(LTRIM(RTRIM(CM.CityName)),', ',LTRIM(RTRIM(SM.StateShortName)),' ', LTRIM(RTRIM(COM.CountryShortName)))        
        IN (select replace(Data,'!~!',',') from dbo.split(@LocationName, ',') )        
                 END;        
             ELSE        
                 BEGIN        
                     INSERT INTO @tmpLocation(LocationID)        
                            SELECT DISTINCT CityID        
                            FROM CityMaster WITH (NOLOCK);        
                 END;        
           
    IF @RequirementCode IS NOT NULL AND @RequirementCode <> ''        
    BEGIN        
     SELECT @RequirementID = RequirementID FROM RequirementMaster WITH(NOLOCK) WHERE RequirementCode = @RequirementCode        
    END        
        
             ----------Select * from HiringStatusMaster        
             -----------   Hired Candidate List. Hired Status = 2        
     ;WITH CTE AS(        
       SELECT       DISTINCT              MS.MultipleSelectionID,        
                    CASE        
                        WHEN @CompanyID = 1        
                             OR (@CompanyID <> 1        
                               --AND CMs.IsVisible = 1        
         )        
       THEN CMs.ClientName        
                        ELSE '--'        
                    END ClientName,        
                    ISNULL(cct.ClientContactName, '--') AS VendorManager,        
                    ISNULL(cct.ContactNumber, '') AS ContactNumber,        
                    RM.RequirementCode,        
                    RM.RequirementID,        
                    JTM.JobTitleText,        
                    CM.CandidateID,        
                    ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), cm.Email) AS CandidateName,        
                    CM.Email,        
                    CM.Home,        
                    CM.Mobile,        
                    CM.Fax,        
                    CM.Work,        
                    CM.WorkExt,        
                    ms.ActionTakenDate    ,        
                    --,UM.DisplayUserName as SubmittedBy -commented by nehal         
                     SubmittedBy = SubUM.DisplayUserName,           
                    am.ActionName AS CurrentAction,        
                    SubmissionStatus = 'Shortlisted',        
                    ActM.DisplayUserName AS AccountManager,        
                    CTM.CityName+', '+STM.StateShortName AS Location,        
    --CASE WHEN OAM.ContractTypeID = 1 THEN 'Direct' ELSE 'Contingent'        
    '' AS HireType,        
    RM.ClientJobCode,        
    HiringManagers = STUFF        
            (        
                (        
                    SELECT CONCAT('; ', CHMM.ClientHiringManagerName)        
                    FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)        
                        INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID        
                    WHERE RM.RequirementID = RHMT.RequirementID        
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
                                SELECT 1        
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
                                SELECT ISNULL(NULLIF(CONCAT(CHCM.CityName,       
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
                    WHERE RM.RequirementID = RHMT.RequirementID        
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
                                SELECT 1        
                                FROM DepartmentMaster DM WITH (NOLOCK)        
                                WHERE DM.DepartmentID = CHMM.DepartmentID        
                            )        
                            THEN '; ' +         
                            (        
                                SELECT DM.DepartmentName        
                                FROM DepartmentMaster DM WITH (NOLOCK)        
                                WHERE DM.DepartmentID = CHMM.DepartmentID        
                            )        
                            ELSE CONCAT('; ', '--')        
                        END        
                    FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)        
                        INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID        
                    WHERE RM.RequirementID = RHMT.RequirementID        
                    FOR XML PATH('')        
                )        
                , 1, 1, ''        
            ),        
        RequirementLocation =  COALESCE(VAD1.CityName+', ', '')+COALESCE(VAD1.StateShortName+' ', '')         
      --,ISNULL(E.EmploymentStartDate,'') AS ProjectStartDate,        
      ,NULL AS ProjectStartDate,        
      SP.CompanyName as SupportProvider,DM.DepartmentName as JobDepartment        
             FROM MultipleSelection MS WITH (NOLOCK)        
                INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = Ms.SelectionID        
                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID        
       LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=S.SelectionID AND subMS.ActionTaken=3        
      LEFT JOIN UserMaster SubUM WITH (NOLOCK) ON SubUM.UserID = subMS.UserID                                            
                  INNER JOIN dbo.ShortlistedMaster AS SSM WITH (NOLOCK) ON SSM.MultipleSelectionID =  MS.MultipleSelectionID        
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID        
      INNER JOIN CompanyMaster SP WITH(NOLOCK) On SP.CompanyID = CM.CompanyID        
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID        
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID        
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID        
                  INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID = RM.ClientID        
                  LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON Rvm.RequirementID = RM.RequirementID        
                  LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID = rvm.ClientContactTxnID        
                  INNER JOIN ActionMaster AM WITH (NOLOCK) ON SS.ActionID = AM.ActionID        
                  LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID --LEFT JOIN  UserMaster RC WITH (NOLOCK) on RC.UserID=RUt.ResourceCoordinator        
                  LEFT OUTER JOIN UserMaster ActM WITH (NOLOCK) ON ActM.UserID = RUt.AccountManager        
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID        
                  LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID              
                  LEFT JOIN AddressMaster ADM WITH (NOLOCK) ON ADM.AddressID = CCTX.AddressID        
                  LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = ADM.ZIPCodeID        
                  LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID        
                  LEFT JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID        
     LEFT JOIN vw_RequirementLocation RML WITH (NOLOCK) ON RM.RequirementID= RML.RequirementID        
     LEFT JOIN @tmpLocation tt ON tt.LocationID = RML.CityID        
     LEFT JOIN vw_AddressDetail VAD1 WITH (NOLOCK) ON VAD1.AddressID= RML.AddressID         
     LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID= RM.DepartmentID        
             WHERE         
     (@StartDate IS NULL OR @EndDate IS NULL AND 1=1)                           
       AND SS.ActionID = 4        
                   AND Ms.ActionTaken = 4        
                   AND RM.CompanyID = @CompanyID        
                   AND (((@CID IS NULL        
                         OR @CID = 0)        
                        AND (@ClientIDs IS NOT NULL AND @ClientIDs <> '' AND RM.ClientID IN        
       (        
        SELECT Data        
        FROM dbo.Split(@ClientIDs, ',')        
       )))        
                       OR ((@CID IS NOT NULL        
                            AND @CID > 0 )        
                           AND RM.ClientID = @CID))        
                 
                   AND (((@RequirementID IS NULL        
                          OR @RequirementID = 0)        
                         AND 1 = 1)        
                        OR ((@RequirementID IS NOT NULL        
                             AND @RequirementID > 0)        
        AND RM.RequirementID = @RequirementID        
                           -- AND EXISTS        
                           --(        
                           --    SELECT 1       
                           --    FROM RequirementAssignTxn RAT WITH (NOLOCK)        
                           --    WHERE RAT.RequirementID = @RequirementID        
                           --          AND rat.RequirementID = rm.RequirementID        
                           --)        
         ))        
         AND RST.StatusID <> 10        
       AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND RM.DepartmentID = @DepartmentID)        
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))        
      AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))        
      AND ((@LocationID IS NOT NULL        
        AND RML.CityID IN (SELECT CAST(Data AS INT) FROM dbo.Split(@LocationID, ','))) OR (@LocationID IS NULL AND 1 = 1))        
  AND ((@SearchText='""' AND 1=1)        
     OR (@SearchText<>'""' AND Contains(RM.RequirementCode,@SearchText) OR Contains(JTM.JobTitleText,@SearchText)))                  
     --for filtrabl grid option                  
     AND ((@Value='""' AND 1=1)                  
      OR (@Value<>'""' AND @Condition=2 AND @ColumnName='JobTitleText' AND Contains(JTM.JobTitleText,@value))                  
      OR (@Value<>'""' AND @Condition=2 AND @ColumnName='RequirementCode' AND Contains(Rm.RequirementCode ,@value))                  
                        
      OR (@Value<>'""' AND @Condition=1 AND @ColumnName='JobTitleText' AND JTM.JobTitleText=@value)                  
      OR (@Value<>'""' AND @Condition=1 AND @ColumnName='RequirementCode' AND Rm.RequirementCode=@value)                  
                  
      OR (@Value<>'""' AND @Condition=10 AND @ColumnName='JobTitleText' AND JTM.JobTitleText<>@value)                  
      OR (@Value<>'""' AND @Condition=10 AND @ColumnName='RequirementCode' AND Rm.RequirementCode<>@value))      
      )        
       SELECT COUNT(0) OVER() AS TotalCount,* FROM CTE        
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
             OFFSET @FIRSTRECORD ROWS        
             FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);        
        
             SET NOCOUNT OFF;        
         END TRY        
         BEGIN CATCH        
             EXEC uspErrorHandling;        
         END CATCH;        
     END;

GO

