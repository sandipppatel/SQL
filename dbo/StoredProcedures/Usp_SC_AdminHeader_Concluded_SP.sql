
    
    
CREATE PROCEDURE [Usp_SC_AdminHeader_Concluded_SP]       
      
/*      
--===========================================================          
--Author  : Ravisha        
--Updated On : 01 July 2024        
--Description : Get detail of Admin Header.          
--Parameters : Exec [Usp_SC_AdminHeader_Concluded_SP]        
--===========================================================  */      
--DECLARE      
@PageNo              INT           = 1,      
@PageSize          INT           = 10,      
@ActionID          INT           = 7,      
@StartDate          DATETIME       = NULL,      
@EndDate          DATETIME       = NULL,      
@LocationID     VARCHAR(100)      = '0',      
@CompanyID          INT           = 1,      
@ClientID          INT           = 0,      
@RequirementID      INT           = 0,      
@FilterBy          INT           = 1,        
@Flag              INT           = 0,      
@DepartmentID      INT           = 0,      
@CostCenterNumber VARCHAR(100) = NULL,      
@LocationName      VARCHAR(1000) = NULL,      
@RequirementCode         VARCHAR(100) = NULL,      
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
             --IF @StartDate IS NULL      
             --    BEGIN      
             --        SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()));      
             --    END;      
             --IF @EndDate IS NULL      
             --    BEGIN      
             --        SET @EndDate = GETDATE();      
             --    END;      
    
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
    
   -- DECLARE @Inhouse INT =0,@InHouseClientID INT = -1      
    DECLARE @ClientIDs VARCHAR(1000) = NULL, @CID INT = 0      
    --IF @ClientID = 110      
    --BEGIN      
    --SET @Inhouse = 1      
    --END      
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
             IF @LocationID = 'null'      
                OR @LocationID = '0'      
                OR @LocationID = ''      
                OR @LocationID = '1'      
                 BEGIN      
                     SET @LocationID = NULL;      
                 END;      
         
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
      
             SELECT COUNT(VGAH.MultipleSelectionID) OVER() TotalCount,      
                    VGAH.MultipleSelectionID,      
                    CASE      
                        WHEN @CompanyID = 1      
                             OR (@CompanyID <> 1      
                                 --AND CLI.IsVisible = 1      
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
                    ActionTakenDate =CASE      
                                                   WHEN @FilterBy = 5      
                                                   THEN enddate.EEDate      
                                                   ELSE E.ModifiedDate      
                                               END,      
                    SubmittedBy = VGAH.DisplayUserName,      
                    VGAH.ActionName AS CurrentAction,      
                    SubmissionStatus = HSM.HiringStatusText,      
                    AM.DisplayUserName AS AccountManager,      
                    EPSD.ProjectStatusComment,      
                    ems.EmploymentProjectStatusText,      
                    CTM.CityName+', '+STM.StateShortName AS Location,      
                    --CONVERT(VARCHAR(15),EPSD.AnticipatedDate,101) AS AnticipatedDate,      
                    VGAH.ClientJobCode,      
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
                                                          SELECT ISNULL(NULLIF(CONCAT(CHCM.CityName, ' ', NULLIF(CONCAT(CHSM.StateShortName, ''), '')), ' '), '--')      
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
                                                    ), 1, 1, ''),DM.DepartmentName as JobDepartment      
                    --TransferredTo.RequirementCode AS TransferredToRequirementCode,      
                    --TransferredTo.RequirementID AS TransferredToRequirementID      
             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)      
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID      
      INNER JOIN [VW_GeneralisedAdminHeader]AS VGAH ON VGAH.MultipleSelectionID=otxn.MultipleSelectionID AND VGAH.ActionTaken in (7)      
    INNER JOIN RequirementMASter RM WITH (NOLOCK) ON VGAH.RequirementID = rm.RequirementID      
    LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID      
      LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=VGAH.SelectionID AND subMS.ActionTaken=3      
      INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID      
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID      
       LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = VGAH.AccountManager      
                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID      
                  LEFT OUTER JOIN      
             (      
                 SELECT EmploymentOATXNID,      
                        EmploymentExpectedEndDate AS EEDate,      
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank      
                 FROM EmploymentEnd WITH (NOLOCK)      
             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID      
                          AND enddate.destrank = 1      
                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID      
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID      
      LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = VGAH.CandidateID      
      LEFT JOIN AddressMaster ADM WITH (NOLOCK) ON ADM.AddressID = VGAH.AddressID      
                  LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = ADM.ZIPCodeID      
                  LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID      
                  LEFT JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID      
             --     LEFT OUTER JOIN      
             --(      
             --    SELECT RM1.RequirementID,      
             --           RM1.RequirementCode,      
             --           S.CandidateID,      
             --           TCT.CreatedDate      
             --    FROM TransferredCandidateTxn TCT WITH (NOLOCK)      
             --         INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON TCT.NewMultipleSelectionID = MS1.MultipleSelectionID      
             --         INNER JOIN Selection S WITH (NOLOCK) ON MS1.SelectionID = S.SelectionID      
             --         INNER JOIN RequirementMaster RM1 WITH (NOLOCK) ON S.RequirementID = RM1.RequirementID      
             --) TransferredTo ON TransferredTo.CandidateID = SS.CandidateID      
     LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = VGAH.RequirementID      
     LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID= VGAH.DepartmentID      
        LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID      
             WHERE VGAH.StatusID <> 10      
                   AND ((@StartDate IS NULL      
                         OR @EndDate IS NULL      
                         AND 1 = 1)      
                        OR ((@FilterBy = 5      
        AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE)      
      AND (CAST(ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE))      
                            --OR (@FilterBy = 9      
                            --    AND ISNULL(ISNULL(ISNULL(TransferredTo.CreatedDate, enddate.EEDate), E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate)      
         OR (@Flag = 0 AND (ISNULL(ISNULL(E.ModifiedDate, E.CreatedDate), enddate.EEDate) BETWEEN @StartDate AND @EndDate)) OR      
          (@Flag = 1 AND ((CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE))      
      AND (CAST(ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE))))      
                   AND ((@FilterBy = 1      
                         AND (epsd.EmploymentProjectStatusMasterID NOT IN(1, 9) --11, 12, 13      
       ))      
             OR (@FilterBy = 2      
                 AND epsd.EmploymentProjectStatusMasterID IN(2, 3, 4, 5, 6, 7))      
                  OR (@FilterBy = 3      
                      AND epsd.EmploymentProjectStatusMasterID IN(8))      
                                                      OR (@FilterBy = 4      
                                                          AND epsd.EmploymentProjectStatusMasterID IN(10))      
                                          OR (@FilterBy = 5      
                                              AND epsd.EmploymentProjectStatusMasterID IN(9))      
                    OR (@FilterBy = 6      
                        AND epsd.EmploymentProjectStatusMasterID IN(12))      
             OR (@FilterBy = 7      
                 AND epsd.EmploymentProjectStatusMasterID IN(6))      
             OR (@FilterBy = 8      
                 AND epsd.EmploymentProjectStatusMasterID IN(3)))      
                 AND ((@CompanyID = 1      
                       AND 1 = 1)      
                      OR (@CompanyID > 1      
                          AND @FilterBy <> 1      
                          AND VGAH.CompanyID = @CompanyID))      
         AND (((@CID IS NULL      
                         OR @CID = 0)      
                        AND (@ClientIDs IS NOT NULL AND @ClientIDs <> '' AND VGAH.ClientID IN      
       (      
        SELECT Data      
        FROM dbo.Split(@ClientIDs, ',')      
       )))      
                       OR ((@CID IS NOT NULL      
                            AND @CID > 0 --AND @CID <> @InHouseClientID  
       )      
                           AND VGAH.ClientID = @CID))      
 --               AND ((@Inhouse>0 AND 1=1)      
 --OR( @Inhouse=0 AND       
 --       (VGAH.ClientID<>@InHouseClientID)))    
   AND ((@RequirementID IS NOT NULL AND @RequirementID > 0 AND VGAH.RequirementID = @RequirementID)     
   OR ((@RequirementID IS NULL OR @RequirementID = 0) AND 1=1))   
        AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND VGAH.DepartmentID = @DepartmentID)      
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))      
      AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND VGAH.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))      
      AND ((@LocationID IS NOT NULL      
        AND ReqLocation.CityID IN (SELECT CAST(Data AS INT) FROM dbo.Split(@LocationID, ','))) OR (@LocationID IS NULL AND 1 = 1))      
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
             ORDER BY     
    CASE                
      WHEN @OrderBy = 'JobTitleText' AND @SortBy = 0                
                    THEN JT.JobTitleText                
                END ASC,                
    CASE                
                    WHEN @OrderBy = 'JobTitleText' AND @SortBy = 1                
                    THEN JT.JobTitleText                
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
                    THEN RM.RequirementID                
                END DESC,                
                CASE                
                    WHEN @OrderBy = 'RequirementID' AND @SortBy = 0                
                    THEN RM.RequirementID                
                END DESC,                
                CASE                
                    WHEN @OrderBy = 'MultipleSelectionID'                
                        AND @SortBy = 0                
                    THEN VGAH.MultipleSelectionID                
                END ASC,                
                CASE                
                    WHEN @OrderBy = 'MultipleSelectionID' AND @SortBy = 1                
                    THEN VGAH.MultipleSelectionID                
                END DESC,               
                CASE                
                    WHEN @OrderBy = 'ActionTakenDate' AND @SortBy = 0                
                    THEN VGAH.ActionTakenDate                
                END ASC,                
                CASE                
                    WHEN @OrderBy = 'ActionTakenDate' AND @SortBy = 1                
                    THEN VGAH.ActionTakenDate                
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

