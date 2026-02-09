
        
        
        
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_ConvertedToHireList]         
        
/*        
Author  : Ravisha        
Created On : 17-May-2024         
Description : AdminHeader Concluded details...............        
*/        
 /*
 Srno.		UpdatedBy			UpdatedOn			Comment
 1.			Brijesh				09-June-2025		Replaced StatusID <> 7 with 10 (Pipeline)
 */
--  declare      
@PageNo     INT     = 1,        
@PageSize    INT     = 10,        
@StartDate    DATETIME    = NULL,        
@EndDate    DATETIME    = NULL,        
@LocationID     VARCHAR(100)      = '0',        
@CompanyID    INT     = 0,        
@ClientID    INT     = 0,        
@RequirementID   INT     = 0,        
@FilterBy    INT     = 0,        
@Flag     INT     = 0,        
@DepartmentID   INT     = 0,        
@CostCenterNumber VARCHAR(100) = NULL,      
@OrderBy       VARCHAR(50) = 'MultipleSelectionID',                  
@SortBy        BIT  = 0,       
@SearchText VARCHAR(150)='""' ,                 
@FilterText VARCHAR(250)=NULL        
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
        
             IF @LocationID = 'null'        
                OR @LocationID = '0'        
                OR @LocationID = ''        
                OR @LocationID = '1'        
                 BEGIN        
      SET @LocationID = NULL;        
                 END;        
           
   --DECLARE @tmpLocation TABLE(LocationID INT);        
   --          IF(@LocationID IS NOT NULL)        
   --              BEGIN        
   --                  INSERT INTO @tmpLocation(LocationID)        
   --                         SELECT CAST(Data AS INT)        
   --                         FROM dbo.Split(@LocationID, ',');        
   --              END;        
             --ELSE        
             --    BEGIN        
             --        INSERT INTO @tmpLocation(LocationID)        
             --               SELECT CityID        
             --               FROM CityMAster WITH (NOLOCK);        
             --    END;        
             ;WITH CTE AS (SELECT DISTINCT        
                    VGAH.MultipleSelectionID,        
                    CASE        
                        WHEN @CompanyID = 1        
                             OR (@CompanyID <> 1        
                                 AND VGAH.IsVisible = 1)        
                        THEN VGAH.ClientName        
                        ELSE '--'        
             END ClientName,        
                    ISNULL(VGAH.ClientContactName, '--') AS VendorManager,                            ISNULL(VGAH.ContactNumber, '') AS ContactNumber,        
                    VGAH.RequirementCode,        
                    VGAH.RequirementID,        
                    VGAH.JobTitleText,        
                    VGAH.CandidateID,        
                    ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), VGAH.Email) AS CandidateName,        
     VGAH.SourceText + CASE WHEN LEN(ISNULL(VGAH.SecondarySourceText,'-'))> 1 THEN ' - ' + VGAH.SecondarySourceText ELSE '' END AS CandidateSource,        
                    VGAH.Email,        
                    VGAH.Home,        
                    VGAH.Mobile,        
                    VGAH.Fax,        
                    VGAH.Work,        
                    VGAH.WorkExt,        
                    ActionTakenDate = CASE        
                                          WHEN @FilterBy = 9        
                                          THEN TransferredTo.CreatedDate        
                                          ELSE CASE        
                                                   WHEN enddate.EEDate IS NOT NULL AND enddate.EEDate <> ''        
                                                   THEN enddate.EEDate        
                                                   ELSE E.ModifiedDate        
                                               END        
                                      END,        
                    SubmittedBy = VGAH.DisplayUserName,        
                    VGAH.ActionName AS CurrentAction,        
                    SubmissionStatus = HSM.HiringStatusText,        
                    AM.DisplayUserName AS AccountManager,        
                    EPSD.ProjectStatusComment,        
                    ems.EmploymentProjectStatusText,        
                    CTM.CityName+', '+STM.StateShortName AS Location,        
                    CONVERT(VARCHAR(15),EPSD.AnticipatedDate,101) AS AnticipatedDate,        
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
                                                    ), 1, 1, ''),        
                    TransferredTo.RequirementCode AS TransferredToRequirementCode,        
                    TransferredTo.RequirementID AS TransferredToRequirementID,        
     CONVERT(VARCHAR(15),EPSD.SelectedForConversionDate,101) AS SelectedForConversionDate,DM.DepartmentName as JobDepartment,        
     ISNULL(OAM.OfferAcceptedStartDate, '') AS ProjectStartDate,        
     ISNULL(OAM.OfferAcceptedEndDate, '') AS ProjectEndDate,        
     ISNULL(E.EmploymentStartDate,'') AS EmployementStartDate,        
     ISNULL(enddate.EEDate,'') AS EmployementEndDate        
     , VGAH.CandidateCode      
        
        
              FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)        
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID        
      INNER JOIN [VW_GeneralisedAdminHeader]AS VGAH ON VGAH.MultipleSelectionID=otxn.MultipleSelectionID AND VGAH.ActionTaken in (7,10)        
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
      LEFT JOIN AddressMaster ADM WITH (NOLOCK) ON ADM.AddressID = VGAH.AddressID        
                  LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = ADM.ZIPCodeID        
                  LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID        
                  LEFT JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID        
      LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID= VGAH.DepartmentID           
      LEFT OUTER JOIN        
             (        
        SELECT RM1.RequirementID,        
                        RM1.RequirementCode,        
                        S.CandidateID,        
                        TCT.CreatedDate        
 FROM TransferredCandidateTxn TCT WITH (NOLOCK)        
  INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON TCT.NewMultipleSelectionID = MS1.MultipleSelectionID        
                      INNER JOIN Selection S WITH (NOLOCK) ON MS1.SelectionID = S.SelectionID        
                      INNER JOIN RequirementMaster RM1 WITH (NOLOCK) ON S.RequirementID = RM1.RequirementID        
             ) TransferredTo ON TransferredTo.CandidateID = VGAH.CandidateID        
     LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = VGAH.RequirementID      
    INNER JOIN RequirementMASter RM WITH (NOLOCK) ON VGAH.RequirementID = rm.RequirementID            
    LEFT JOIN JobTitleMASter JTM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID        
        --LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID        
             WHERE VGAH.StatusID <> 10        
                        AND (((@StartDate IS NULL        
                         OR @EndDate IS NULL)        
                         AND 1 = 1)        
                OR ((@StartDate IS NOT NULL AND @EndDate IS NOT NULL       
                             AND         
        ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate        
        ))        
                        OR (        
      -- (@FilterBy = 5        
      --  AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE)        
      --AND (CAST(ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE)) OR        
                             --AND ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate)        
        --                     (@FilterBy = 9        
        --                        AND ISNULL(ISNULL(ISNULL(TransferredTo.CreatedDate, enddate.EEDate), E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate)        
        --OR         
        -- START CAB 8038        
        (@FilterBy = 6         
   AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE)        
      AND (CAST(ISNULL(EPSD.SelectedForConversionDate, ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate))) AS DATE)) >= CAST(@StartDate AS DATE)) --By Vaibhavi Raval on 7 Sept 2022 - CAB 8236        
      -- END CAB 8038        
                           --OR (ISNULL(ISNULL(E.ModifiedDate, E.CreatedDate), enddate.EEDate) BETWEEN @StartDate AND @EndDate)))        
         OR (@Flag = 0 AND @FilterBy NOT IN (1,3,5,6,7,8,9)        
         AND (ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), OAM.OfferAcceptedEndDate) BETWEEN @StartDate AND @EndDate)) OR        
          (@Flag = 1 AND @FilterBy NOT IN (1,3,5,6,7,8,9) AND ((CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE))        
      AND (CAST(ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE))))        
                   --AND CLI.ClientID <> 110        
                   AND ((@FilterBy = 1         
       AND (epsd.EmploymentProjectStatusMasterID NOT IN(1, 9, 15, 16, 17)) -- IN (3,6,8)        
        --AND (epsd.EmploymentProjectStatusMasterID IN( 3, 6, 8)  - comment by brijesh for dashoard concluded tile count mismatch        
        --AND (epsd.EmploymentProjectStatusMasterID NOT IN(1, 11, 12, 13)         
       --OR (epsd.EmploymentProjectStatusMasterID = 13 AND TransferredTo.CreatedDate BETWEEN @StartDate AND @EndDate)        
       )        
             OR (@FilterBy = 2        
                 AND epsd.EmploymentProjectStatusMasterID IN(2, 3, 4, 5, 6, 7))        
                  OR (@FilterBy = 3        
                      AND epsd.EmploymentProjectStatusMasterID IN(8))        
                                                      OR (@FilterBy = 4        
                                AND epsd.EmploymentProjectStatusMasterID IN(10))        
                                          OR (@FilterBy = 5        
   AND epsd.EmploymentProjectStatusMasterID IN(9) AND HSM.HiringStatusID = 2) -- HiringStatusID = 2 for 'Converted To Hire'        
                    OR (@FilterBy = 6        
                        AND epsd.EmploymentProjectStatusMasterID IN(16)) -- HiringStatusID = 2 for 'Selected for conversion'        
             OR (@FilterBy = 10        
                 AND epsd.EmploymentProjectStatusMasterID IN(6))        
             OR (@FilterBy = 8        
                 AND epsd.EmploymentProjectStatusMasterID IN(3))        
     OR (@FilterBy = 9        
                         AND epsd.EmploymentProjectStatusMasterID IN(17)))        
                 AND ((@CompanyID = 1        
                       AND 1 = 1)        
                      OR (@CompanyID > 1        
                          AND @FilterBy <> 1        
                          AND VGAH.CompanyID = @CompanyID))        
                  and (((@ClientID is not null and @ClientID <> 0 ) and VGAH.ClientID = @ClientID )                
       OR        
      ((@ClientID is null or @ClientID = 0) and 1=1))        
                 AND (((@RequirementID IS NULL        
                        OR @RequirementID = 0)        
                       AND 1 = 1)        
                      OR ((@RequirementID IS NOT NULL        
                           AND @RequirementID > 0)        
                          AND VGAH.RequirementID = @RequirementID))        
        AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND VGAH.DepartmentID = @DepartmentID)        
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))        
      AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND VGAH.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))        
      AND ((@LocationID IS NOT NULL        
        AND ReqLocation.StateID IN (SELECT CAST(Data AS INT) FROM dbo.Split(@LocationID, ','))) OR (@LocationID IS NULL AND 1 = 1))        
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
        
        SELECT COUNT(MultipleSelectionID) OVER() TotalCount, * FROM CTE        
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
      OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY            
             OPTION(RECOMPILE);        
    ;        
        
             SET NOCOUNT OFF;        
         END TRY        
         BEGIN CATCH        
             EXEC uspErrorHandling;        
         END CATCH;        
     END;

GO

