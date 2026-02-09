        
      
CREATE procedure [dbo].[Usp_SC_AdminHeader_Hired]                       
-- =============================================                          
-- Author:  Haresh Kyada                          
-- Create date: 22/02/2022                          
-- Description: Get the all hired consultants details                          
  --EXEC Usp_SC_AdminHeader_Hired                          
  --@PageNo = 1,                          
  --@PageSize = 20,                          
  --@ClientID = 5,                          
  --@RequirementID = 0,                          
  --@DepartmentID = 0,                          
  --@StartDate = NULL,                          
  --@EndDate = NULL,                          
  --@LocationID = NULL,                          
  --@Flag  = 0,                          
  --@CompanyID = 1,                          
  --@OrderBy = 'RequirementCode',                          
  --@SortBy  = 0 --Asc=0 ,desc=1                          
  --,@IsHiredCount =0                          
  --,@HiringStatusID =6                          
  --,@FlagStatus =0                          
  --,@IncludeTransfer =0                          
  --,@IsHiredCount =0                          
  --,@ContractTypeID =0                          
  --,@SearchText='""'                          
  --,@FilterText ='RequirementCode__10__SA-JPMC-004'                          
-- =============================================                           
/*----------------------------------------------------------------------------------------------------                        
Update History :-                        
----------------------------------------------------------------------------------------------------                        
SrNo.      UpdatedDate          UpdatedBy                  Description                        
1.         26-Apr-2024            Ravisha                    Add CostCenterNumber parameter and change logic as per SA                        
2.         06-June-2025            Brijesh                    Pfizer dashboard issue resolved      
3.         27-Oct-2025          Vaibhavi Raval   If OfferAcceptedContractType is 7 then It should display Direct else Contingent    
----------------------------------------------------------------------------------------------------                        
*/            
@PageNo     INT      = 1,                      
@PageSize    INT      = 200,                      
@StartDate    DATETIME = NULL,                      
@EndDate    DATETIME = NULL,                      
@LocationID    VARCHAR(100)      = null,                      
@HiringStatusID   INT      = null,                      
@CompanyID    INT      = null,                      
@ClientID    INT      = null,                      
@RequirementID   INT      = 0,                      
@ContractTypeID   INT      = 0,                      
@IsHiredCount   INT      = 0,                     
@Flag     INT = 0,                      
@DepartmentID   INT   = 0,                      
@CostCenterNumber  VARCHAR(100) = NULL,                      
@FlagStatus    INT = 0,                     
@SearchText VARCHAR(150)='""' ,                       
@FilterText VARCHAR(250)=NULL ,                    
@OrderBy       VARCHAR(50) = 'MultipleSelectionID',                                
@SortBy        VARCHAR(5)  = 'DESC'                     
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
                         
   DECLARE @tblCondition as table(id int,data varchar(50))                        
    DECLARE @Condition INT,@ColumnName varchar(50),@Value varchar(50)                        
                        
    INSERT INTO @tblCondition (ID,data)                        
    SELECT id,data FROM dbo.split(@FilterText,'_')                         
                          
    SELECT @Condition=data FROM @tblCondition WHERE Id=2                        
    SELECT @ColumnName=data FROM @tblCondition  WHERE Id=1                        
    SELECT @Value=data FROM @tblCondition  WHERE Id=3                        
                  
 --DECLARE @PfizerID INT=0        
 --   select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1       
	IF @StartDate = ''
	BEGIN
		SET @StartDate = NULL;
	END

	IF @EndDate = ''
	BEGIN
		SET @EndDate = NULL;
	END  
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
             -----------   Hired Candidate List. Hired Status = 2                      
     ;WITH CTE AS(                      
             SELECT       DISTINCT              VGAH.MultipleSelectionID,                      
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
                    VGAH.Email,                      
                    VGAH.Home,                      
                    VGAH.Mobile,                      
                    VGAH.Fax,                      
                    VGAH.Work,                      
                    VGAH.WorkExt,                      
                    VGAH.ActionTakenDate    ,                      
                    --,UM.DisplayUserName as SubmittedBy -commented by nehal                       
                     SubmittedBy = VGAH.DisplayUserName,                         
                    VGAH.CurrentAction,                      
                    SubmissionStatus = EPSM.EmploymentProjectStatusText,                      
     VGAH.ClientID,                      
                    ActM.DisplayUserName AS AccountManager,                      
                    RML.City+', '+RML.State AS Location,                      
    CASE WHEN OAM.ContractTypeID = 7 THEN 'Direct' ELSE 'Contingent' END HireType,                      
    VGAH.ClientJobCode,                      
    HiringManagers,                      
    HiringManagerLocations,                      
    HiringManagerDepartments,                      
        RequirementLocation =  COALESCE(RML.City+', ', '')+COALESCE(RML.State+' ', '')                             ,ISNULL(E.EmploymentStartDate,ISNULL(OAM.OfferAcceptedStartDate, '')) AS ProjectStartDate,                      
                      
      CONVERT(VARCHAR(15),ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate),101) as ProjectEndDate,                      
       
     --SP.CompanyName as SupportProvider                      
      ISNULL(dbo.UDF_GetCandidateSourceName(VGAH.CandidateID),'--') AS SupportProvider,                      
      VGAH.EmployeeSID                      
      ,DM.DepartmentName as JobDepartment, VGAH.CandidateCode                    
             FROM [VW_SC_GeneralisedAdminHeader] AS VGAH WITH (NOLOCK)                     
    INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = VGAH.RequirementID                    
    INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = VGAH.JobTitleID                    
       LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=VGAH.SelectionID AND subMS.ActionTaken=3                      
       INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = VGAH.MultipleSelectionID                      
                   INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID                      
                   INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID                      
       LEFT OUTER JOIN UserMaster ActM WITH (NOLOCK) ON ActM.UserID = VGAH.AccountManager                      
       INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID                      
       LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID                      
                   LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID                      
      LEFT OUTER JOIN                   
      (                      
     SELECT EmploymentOATXNID,                      
                        EmploymentExpectedEndDate AS EEDate,                      
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank                      
      FROM EmploymentEnd WITH (NOLOCK)                      
      ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID                      
                    AND enddate.destrank = 1                         
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID                      
                                    
      LEFT JOIN vw_SC_AdminHeader_RequirementLocation RML WITH (NOLOCK) ON RML.RequirementID= VGAH.RequirementID                      
      LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID= VGAH.DepartmentID                            
     LEFT OUTER JOIN                      
             (                      
                 SELECT DISTINCT S.CandidateID,                      
                        TCT.CreatedDate                      
                 FROM TransferredCandidateTxn TCT WITH (NOLOCK)                      
                      INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON TCT.OldMultipleSelectionID = MS1.MultipleSelectionID                      
                      INNER JOIN Selection S WITH (NOLOCK) ON MS1.SelectionID = S.SelectionID                      
       GROUP BY S.CandidateID,TCT.CreatedDate                      
       ) TransferredReqDtl ON TransferredReqDtl.CandidateID = VGAH.CandidateID                      
     WHERE                        
   (                      
    ((@StartDate IS NULL AND @EndDate IS NULL) AND 1=1)                       
    OR                       
    (                      
    @StartDate IS NOT NULL AND @EndDate IS NOT NULL AND                      
     (@FlagStatus > 0                      
AND                      
      (@FlagStatus not in(1,4,5) AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE)                       
      AND (CAST(ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE))                      
     OR          
      (@FlagStatus in(1,4) AND ((EPSD.EmploymentProjectStatusMasterID = 17 AND                       
      ISNULL(ISNULL(ISNULL(TransferredReqDtl.CreatedDate, enddate.EEDate), E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate)                
      OR (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate)))                      
     OR                       
      (@FlagStatus in (2,5) AND (                      
      CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate))                      
                             
     OR                      
      (@FlagStatus in (3) AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate))                      
     )                      
     OR                       
     (@FlagStatus = 0 AND (                            
      ((@Flag = 0 AND @HiringStatusID = 5                       
      AND EPSD.EmploymentProjectStatusMasterID in (15) and OAM.HiringStatusID = 2                      
      ) OR                      
      (@Flag = 1 AND @HiringStatusID = 5                       
      AND EPSD.EmploymentProjectStatusMasterID in (15) and OAM.HiringStatusID = 2                      
      AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate                    
      )                      
       OR                        
      (@HiringStatusID = 6                       
      AND EPSD.EmploymentProjectStatusMasterID in (1) AND OAM.HiringStatusID = 2                      
       AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate                      
      )                  
      OR                          
      (@HiringStatusID = 2 AND OAM.HiringStatusID <> 3 AND OAM.HiringStatusID = 2 AND                       
      ((EPSD.EmploymentProjectStatusMasterID not in (15,17) AND  OAM.ContractTypeID <> 7 AND                       
      (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate))                      
       OR ((EPSD.EmploymentProjectStatusMasterID = 17 AND                       
         ISNULL(ISNULL(ISNULL(TransferredReqDtl.CreatedDate, enddate.EEDate), E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate)                      
         OR (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate))                       
         OR (EPSD.EmploymentProjectStatusMasterID in (15) AND OAM.ContractTypeID = 7 AND                       
         (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) <= CAST(@EndDate AS DATE) )))))                      
      ))                      
     )                      
    )                      
     AND                       
       ((@IsHiredCount = 0 AND 1=1) OR (@IsHiredCount = 1 AND EPSD.EmploymentProjectStatusMasterID IN (1,15) ))                                         
       AND RM.CompanyID = @CompanyID                                    
        and  VGAH.ClientID = @ClientID                       
                   AND (((@RequirementID IS NULL                      
                          OR @RequirementID = 0)                      
                         AND 1 = 1)                      
     OR ((@RequirementID IS NOT NULL                      
                             AND @RequirementID > 0)                      
        AND VGAH.RequirementID = @RequirementID                      
         ))                  
       AND VGAH.StatusID <> 10                      
       AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND VGAH.DepartmentID = @DepartmentID)                      
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))                      
      AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND VGAH.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))                      
      AND ((@LocationID IS NULL AND 1 = 1) OR (@LocationID IS NOT NULL                      
        AND RML.StateID IN (SELECT CAST(Data AS INT) FROM dbo.Split(@LocationID, ','))))                       
      AND VGAH.ActionID = 7 AND VGAH.actionTaken = 7 AND OAM.HiringStatusID <> 3                            
      AND (                                 
       (@FlagStatus > 0 AND                               
       ((@FlagStatus = 1 AND ((@HiringStatusID = 6 AND EPSD.EmploymentProjectStatusMasterID in(1,17))                      
       OR (@HiringStatusID = 2 AND EPSD.EmploymentProjectStatusMasterID in(1,15,17))                      
       ))                       
       OR (@FlagStatus = 2 AND OAM.ContractTypeID = 7 AND EPSD.EmploymentProjectStatusMasterID in (15) AND OAM.HiringStatusID = 2)                      
       OR (@FlagStatus = 3 AND EPSD.EmploymentProjectStatusMasterID in (9,14))                      
       OR (@FlagStatus = 4 AND EPSD.EmploymentProjectStatusMasterID in (1,15,17)  AND OAM.HiringStatusID = 2)                      
       OR (@FlagStatus = 5 AND                       
       (                      
       ((@StartDate IS NOT NULL AND @EndDate IS NOT NULL AND EPSD.EmploymentProjectStatusMasterID IS NOT NULL                       
       AND EPSD.EmploymentProjectStatusMasterID IN (1,9,14,15,17) AND OAM.HiringStatusID = 2)                       
       OR ((@StartDate IS NULL AND @EndDate IS NULL AND EPSD.EmploymentProjectStatusMasterID IN (1,15))))                      
       ))                      
       ))                      
       OR                      
       (@FlagStatus = 0 AND                       
       (@HiringStatusID = 2 AND ((@ContractTypeID = 1 AND EPSD.EmploymentProjectStatusMasterID IN(15)) OR (@ContractTypeID = 0                       
                          
      AND OAM.HiringStatusID = 2                      
       )))                      
       OR                      
       (@HiringStatusID = 6 AND EPSD.EmploymentProjectStatusMasterID in(1) AND EPSD.EmploymentProjectStatusMasterID not in(15,17))                      
       OR                      
       (@HiringStatusID = 5 AND EPSD.EmploymentProjectStatusMasterID in(15) AND OAM.ContractTypeID = 7)                      
       ))                      
                    
      AND ((@SearchText='""' AND 1=1)                        
      OR (@SearchText<>'""' AND (Contains(RM.RequirementCode,@SearchText) OR Contains(JTM.JobTitleText,@SearchText))))                        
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
                --CASE                        
                --    WHEN @OrderBy = 'MultipleSelectionID'                        
                --        AND @SortBy = 'ASC'                        
                --    THEN MultipleSelectionID                        
                --END ASC,                        
                --CASE                  
                --    WHEN @OrderBy = 'MultipleSelectionID' AND @SortBy = 'DESC'                        
                --    THEN MultipleSelectionID                        
                --END DESC,                        
                CASE                        
                    WHEN @OrderBy = 'SubmittedBy' AND @SortBy = 'ASC'                        
                    THEN SubmittedBy                        
                END ASC,                        
                CASE                        
                    WHEN @OrderBy = 'SubmittedBy' AND @SortBy = 'DESC'                        
                    THEN SubmittedBy                        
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
    OFFSET @FIRSTRECORD ROWS                  
    FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);                      
                                  
                      
                      
                      
    SET NOCOUNT OFF;                      
         END TRY                      
         BEGIN CATCH                      
             EXEC uspErrorHandling;                      
         END CATCH;                      
     END;

GO

