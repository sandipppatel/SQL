  
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Offers_SP]         
/*      
--===========================================================        
--Author  : Ravisha      
--Updated On : 01 July 2024      
--Description : Get detail of Admin Header.        
--Parameters : Exec [Usp_SC_AdminHeader_Offers_SP] 1,NULL,NULL,NULL,1,1095,0,NULL,NULL,NULL, 'JPMC-0001'        
--===========================================================     
Parameters :       
  EXEC  [dbo].[Usp_SC_AdminHeader_Offers_SP]      
    @PageNo = 1,      
    @PageSize = 500,      
    @ActionID = 7,      
    @StartDate = N'2015-07-01',      
    @EndDate = N'2015-08-26',      
    @LocationID = 1,      
    @CompanyID = 1,      
    @ClientID = 3      
*/      
      
@PageNo         INT      = 1,      
@PageSize       INT      = 10,      
@ActionID       INT      = 7,      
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
                     SET @PageSize = 10;      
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
             --ELSE      
             --    BEGIN      
             --        INSERT INTO @tmpLocation(LocationID)      
             --               SELECT DISTINCT CityID      
             --               FROM CityMaster WITH (NOLOCK);      
--    END;      
         
    IF @RequirementCode IS NOT NULL AND @RequirementCode <> ''      
    BEGIN      
     SELECT @RequirementID = RequirementID FROM RequirementMaster WITH(NOLOCK) WHERE RequirementCode = @RequirementCode      
    END          
          
             ----------Select * from HiringStatusMaster      
             -----------   Hired Candidate List. Hired Status = 2      
     ;WITH CTE AS(      
             SELECT       DISTINCT              VGAH.MultipleSelectionID,      
                    CASE      
                        WHEN @CompanyID = 1      
                             OR (@CompanyID <> 1      
                                 --AND CMs.IsVisible = 1      
         )      
                        THEN VGAH.ClientName      
                        ELSE '--'      
                    END ClientName,      
                    ISNULL(VGAH.ClientContactName, '--') AS VendorManager,      
                    ISNULL(VGAH.ContactNumber, '') AS ContactNumber,      
                    VGAH.RequirementCode,      
                    VGAH.RequirementID,      
                    VGAH.JobTitleText,      
                    VGAH.CandidateID,      
                    ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), VGAH.Email) AS CandidateName,      
                    VGAH.Email,      
                    VGAH.Home,      
                    VGAH.Mobile,      
                    VGAH.Fax,      
                    VGAH.Work,      
                    VGAH.WorkExt,      
                    VGAH.ActionTakenDate    ,      
                    --,UM.DisplayUserName as SubmittedBy -commented by nehal       
                     SubmittedBy = VGAH.DisplayUserName,         
                    VGAH.ActionName AS CurrentAction,      
                    SubmissionStatus = EPSM.EmploymentProjectStatusText,      
                    ActM.DisplayUserName AS AccountManager,      
                    CTM.CityName+', '+STM.StateShortName AS Location,      
    CASE WHEN OAM.ContractTypeID = 1 THEN 'Direct' ELSE 'Contingent' END HireType,      
    VGAH.ClientJobCode,      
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
                    WHERE VGAH.RequirementID = RHMT.RequirementID      
                    FOR XML PATH('')      
                )      
                , 1, 1, ''      
            ),      
        RequirementLocation =  COALESCE(VAD1.CityName+', ', '')+COALESCE(VAD1.StateShortName+' ', '')       
      ,ISNULL(E.EmploymentStartDate,'') AS ProjectStartDate,      
      SP.CompanyName as SupportProvider,DM.DepartmentName as JobDepartment      
    FROM VW_GeneralisedAdminHeader AS VGAH WITH (NOLOCK)      
  INNER JOIN RequirementMASter RM WITH (NOLOCK) ON VGAH.RequirementID = rm.RequirementID      
    LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID      
       LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=VGAH.SelectionID AND subMS.ActionTaken=3      
       INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = VGAH.MultipleSelectionID      
                   INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID      
       LEFT JOIN CompanyMaster SP WITH(NOLOCK) On SP.CompanyID = VGAH.CompanyID      
       LEFT OUTER JOIN UserMaster ActM WITH (NOLOCK) ON ActM.UserID = VGAH.AccountManager      
       INNER JOIN EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID      
       INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID      
       LEFT OUTER JOIN Employment E WITH (NOLOCK) ON eOTxn.EmploymentOATXNID = E.EmploymentOATXNID             
      LEFT OUTER JOIN      
      (      
          SELECT EmploymentOATXNID,      
                 EmploymentExpectedEndDate AS EEDate,      
                 ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank      
        FROM EmploymentEnd WITH (NOLOCK)      
      ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID      
                          AND enddate.destrank = 1      
        LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID      
                  LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = VGAH.CandidateID      
                  LEFT JOIN AddressMaster ADM WITH (NOLOCK) ON ADM.AddressID = CCTX.AddressID      
                  LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = ADM.ZIPCodeID      
                  LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID      
                  LEFT JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID      
        LEFT JOIN vw_RequirementLocation AS RML WITH (NOLOCK) ON RML.RequirementID = VGAH.RequirementID      
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = RML.CityID      
         LEFT JOIN vw_AddressDetail VAD1 WITH (NOLOCK) ON VAD1.AddressID= RML.AddressID       
      LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID= VGAH.DepartmentID      
      WHERE      
      VGAH.ActionID = 7      
                   AND VGAH.actionTaken = 7      
                   --AND OAM.HiringStatusID IN (2)      
       --AND EPSD.EmploymentProjectStatusMasterID IN (1)      
                   AND ((VGAH.CompanyID = @CompanyID))      
                   AND (((@CID IS NULL      
                         OR @CID = 0)      
                        AND (@ClientIDs IS NOT NULL AND @ClientIDs <> '' AND VGAH.ClientID IN      
       (      
        SELECT Data      
        FROM dbo.Split(@ClientIDs, ',')      
       )))      
                       OR ((@CID IS NOT NULL      
                            AND @CID > 0)      
                           AND VGAH.ClientID = @CID))      
                   AND (((@RequirementID IS NULL      
                          OR @RequirementID = 0)      
                         AND 1 = 1)      
                        OR ((@RequirementID IS NOT NULL      
                             AND @RequirementID > 0)      
                            AND VGAH.RequirementID = @RequirementID))      
                   AND VGAH.StatusID <> 10      
          
        AND ((@DepartmentID = 0 AND 1=1) OR (@DepartmentID > 0 AND VGAH.DepartmentID = @DepartmentID))      
 AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND VGAH.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))      
        AND ((@LocationName IS NOT NULL      
                  AND CONCAT(LTRIM(RTRIM(RML.City)),', ',LTRIM(RTRIM(RML.StateShortName)),' ', LTRIM(RTRIM(RML.CountryShortName))) IN      
                  (      
     SELECT replace(Data,'!~!',',')      
                    FROM dbo.Split(@LocationName, ',')      
                  )) OR (@LocationName IS NULL AND 1 = 1))     
       AND ((@SearchText='""' AND 1=1)      
     OR (@SearchText<>'""' AND Contains(RM.RequirementCode,@SearchText) OR Contains(JT.JobTitleText,@SearchText)))                
     --for filtrabl grid option                
     AND ((@Value='""' AND 1=1)                
      OR (@Value<>'""' AND @Condition=2 AND @ColumnName='JobTitleText' AND Contains(JT.JobTitleText,@value))                
      OR (@Value<>'""' AND @Condition=2 AND @ColumnName='RequirementCode' AND Contains(Rm.RequirementCode ,@value))                
                      
      OR (@Value<>'""' AND @Condition=1 AND @ColumnName='JobTitleText' AND JT.JobTitleText=@value)                
      OR (@Value<>'""' AND @Condition=1 AND @ColumnName='RequirementCode' AND Rm.RequirementCode=@value)                
                
      OR (@Value<>'""' AND @Condition=10 AND @ColumnName='JobTitleText' AND JT.JobTitleText<>@value)                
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

