


           
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Concluded]                   
/*  
============================================================================================
 Author       : Haresh Kyada  
 Created On   : 23-Feb-2025  
 Description  : AdminHeader - AdminHeader Concluded details  
============================================================================================

 Change History:
 -------------------------------------------------------------------------------------------
 | SrNo | UpdatedDate | UpdatedBy     | Description                                         |
 |------|-------------|---------------|-----------------------------------------------------|
 | 1    | 26-Apr-2024 | Ravisha       | Added CostCenterNumber parameter and updated logic |
 | 2    | 06-Jun-2025 | Brijesh       | Pfizer dashboard issue resolved                     |
 | 3    | 06-Aug-2025 | Haresh Kyada  | Added Pfizer ClientID-based conditional logic       |
	Pfizer ClientID Logic:
	  1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.
	  2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).
	  3. Else (for other clients), allow all (1 = 1).
	  4. Ensure RM.ClientID = @ClientID always.

 Sample Execution:
 EXEC Usp_SC_AdminHeader_Concluded                  
     @PageNo = 1,                  
     @PageSize = 20,                  
     @ClientID = 5,                  
     @RequirementID = 0,                  
     @DepartmentID = 0,                  
     @StartDate = NULL,                  
     @EndDate = NULL,                  
     @LocationID = NULL,                  
     @Flag = 1,                  
     @CompanyID = 1,                  
     @OrderBy = 'RequirementCode',                  
     @SortBy = 0, -- Asc = 0, Desc = 1                  
     @FilterBy = 1,                  
     @SearchText = NULL,                  
     @FilterText = NULL                  
*/ 
           
                
@PageNo INT= 1,                  
@PageSize INT= 20,                  
@ClientID INT= 0,                  
@RequirementID INT= 0,                  
@DepartmentID INT= 0,                  
@StartDate DATETIME= NULL,                  
@EndDate DATETIME= NULL,                  
@LocationID VARCHAR(2000)= NULL,                  
@Flag INT = 0,                  
@CompanyID INT= 0,                  
@OrderBy VARCHAR(20) = 'RequirementCode',                  
@SortBy BIT = 0 --Asc=0 ,desc=1 a                 
,@FilterBy int=0                  
,@SearchText VARCHAR(150)='""'                  
,@FilterText VARCHAR(250)=NULL                
,@CostCenterNumber varchar(100) = NULL                
AS                  
     BEGIN                  
         BEGIN TRY                  
             SET NOCOUNT ON;                                
    --                DECLARE @PfizerID INT=0
			 --select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1  

                     
   DECLARE @tblCondition as table(id int,data varchar(50))                  
   DECLARE @Condition INT,@ColumnName varchar(50)                  
   ,@Value varchar(50)                  
                  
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
   --DECLARE @tmpLocation TABLE(LocationID INT);                  
                    
   DECLARE @firstRecord INT;                    
   IF @PageSize IS NULL                  
    BEGIN                  
     SET @PageSize = 20;                  
    END;                  
   SET @firstRecord = (@PageNo - 1) * @PageSize;                  
                          
   
      
             ;WITH CTE AS (                  
    SELECT DISTINCT                   
     VGAH.MultipleSelectionID,                
                    CASE                
                        WHEN @CompanyID = 1                
                             OR (@CompanyID <> 1                
                                 AND VGAH.IsVisible = 1)                
                        THEN VGAH.ClientName                
                        ELSE '--'                
             END ClientName,                
    ISNULL(VGAH.VendorManager, '--') AS VendorManager,                
    ISNULL(VGAH.ContactNumber, '') AS ContactNumber,                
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
    VGAH.CurrentAction,                
    SubmissionStatus = HSM.HiringStatusText,                
    AM.DisplayUserName AS AccountManager,                
    EPSD.ProjectStatusComment,                
    ems.EmploymentProjectStatusText,                
    CTM.CityName+', '+STM.StateShortName AS Location,                
    CONVERT(VARCHAR(15),EPSD.AnticipatedDate,101) AS AnticipatedDate,                
    VGAH.ClientJobCode,                
    HiringManagers,                
    HiringManagerLocations ,                
    HiringManagerDepartments ,                
    TransferredTo.RequirementCode AS TransferredToRequirementCode,                
    TransferredTo.RequirementID AS TransferredToRequirementID,                
     CONVERT(VARCHAR(15),EPSD.SelectedForConversionDate,101) AS SelectedForConversionDate,DM.DepartmentName as JobDepartment,                
     ISNULL(OAM.OfferAcceptedStartDate, '') AS ProjectStartDate,                
     ISNULL(OAM.OfferAcceptedEndDate, '') AS ProjectEndDate,                
     ISNULL(E.EmploymentStartDate,'') AS EmployementStartDate,                
     ISNULL(enddate.EEDate,'') AS EmployementEndDate,              
     VGAH.CandidateCode              
    FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)                
      INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID                
      INNER JOIN [VW_SC_GeneralisedAdminHeader] AS VGAH ON VGAH.MultipleSelectionID=otxn.MultipleSelectionID AND VGAH.ActionTaken in (7,10)                
   LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = VGAH.RequirementID              
   LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = VGAH.JobTitleID              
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
     LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = VGAH.RequirementID                
             WHERE VGAH.StatusID <> 10                
                        AND (((@StartDate IS NULL                
                         OR @EndDate IS NULL)                
                         AND 1 = 1)              
                        OR (                     
        (@FilterBy = 6                 
   AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE)                
      AND (CAST(ISNULL(EPSD.SelectedForConversionDate, ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate))) AS DATE)) >= CAST(@StartDate AS DATE)) --By Vaibhavi Raval on 7 Sept 2022 - CAB 8236                
         OR (@Flag = 0 AND @FilterBy NOT IN (1,3,5,6,7,8,9)                
         AND (ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), OAM.OfferAcceptedEndDate) BETWEEN @StartDate AND @EndDate)) OR     
          (@Flag = 1 AND @FilterBy NOT IN (1,3,5,6,7,8,9) AND ((CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE))                
      AND (CAST(ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE))))                
                                
                   AND ((@FilterBy = 1  AND epsd.EmploymentProjectStatusMasterID NOT IN(1, 9, 14, 15, 16, 17)              
              )                
             OR (@FilterBy = 2                
                 AND epsd.EmploymentProjectStatusMasterID IN(2, 3, 4, 5, 6, 7))                
                  OR (@FilterBy = 3                
                      AND epsd.EmploymentProjectStatusMasterID IN(8))                
                                                      OR (@FilterBy = 4                
                                AND epsd.EmploymentProjectStatusMasterID IN(12))                
                                          OR (@FilterBy = 5                
                           AND epsd.EmploymentProjectStatusMasterID IN(9,14) AND HSM.HiringStatusID = 2) -- HiringStatusID = 2 for 'Converted To Hire'                
                    OR (@FilterBy = 6                
                        AND epsd.EmploymentProjectStatusMasterID IN(16)) -- HiringStatusID = 2 for 'Selected for conversion'           
             OR (@FilterBy = 7                
                 AND epsd.EmploymentProjectStatusMasterID IN(6))                
             OR (@FilterBy = 8                
                 AND epsd.EmploymentProjectStatusMasterID IN(3))                
                     OR (@FilterBy = 9                
                         AND epsd.EmploymentProjectStatusMasterID IN(17)))                
                  
				    AND VGAH.CompanyID = @CompanyID                           
						and  VGAH.ClientID = @ClientID    
				  
				                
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
  AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND VGAH.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))                  
    )                  
                  
    SELECT COUNT(MultipleSelectionID) OVER() TotalCount, * FROM CTE                  
                       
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
     THEN Location                  
    END ASC                  
   ,CASE                   
    WHEN @OrderBy = 'Location'                  
     AND @SortBy = 1                  
     THEN Location                  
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
    WHEN @OrderBy = 'AnticipatedDate'                  
     AND @SortBy = 0                  
     THEN AnticipatedDate                  
    END ASC                  
   ,CASE                   
    WHEN @OrderBy = 'AnticipatedDate'                  
     AND @SortBy = 1                  
     THEN AnticipatedDate               
    END DESC                  
   ,CASE                   
    WHEN @OrderBy = 'EmploymentProjectStatusText'                  
     AND @SortBy = 0                  
     THEN EmploymentProjectStatusText                  
    END ASC                  
   ,CASE                   
    WHEN @OrderBy = 'EmploymentProjectStatusText'                  
     AND @SortBy = 1                  
     THEN EmploymentProjectStatusText                  
    END DESC                  
   ,CASE                   
    WHEN @OrderBy = 'ProjectStatusComment'                  
     AND @SortBy = 0                  
     THEN ProjectStatusComment                  
    END ASC                  
   ,CASE                   
    WHEN @OrderBy = 'ProjectStatusComment'                  
     AND @SortBy = 1                  
     THEN ProjectStatusComment                  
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

