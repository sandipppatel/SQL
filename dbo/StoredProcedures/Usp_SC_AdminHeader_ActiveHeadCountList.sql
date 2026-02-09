

CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_ActiveHeadCountList]        
-- =============================================        
-- Author:  Haresh Kyada        
-- Create date: 22/02/2022        
-- Description: Get the all hired consultants details        
  --EXEC [Usp_SC_AdminHeader_ActiveHeadCountList]        
  --@PageNo = 1,        
  --@PageSize = 20,        
  --@ClientID = 5,        
  --@RequirementID = 0,        
  --@DepartmentID = 0,        
  --@StartDate = '01/01/2016',        
  --@EndDate = '12/31/2022',        
  --@LocationID = NULL,        
  --@Flag  = 0,        
  --@CompanyID = 1,        
  --@OrderBy = 'RequirementCode',        
  --@SortBy  = 0 --Asc=0 ,desc=1        
  --,@SearchText='""'        
  --,@FilterText ='RequirementCode__10__SA-JPMC-004'        
-- =============================================        
/*----------------------------------------------------------------------------------------------------      
Update History :-      
----------------------------------------------------------------------------------------------------      
SrNo.      UpdatedDate              UpdatedBy                  Description      
1.         26-Apr-2024            Ravisha                    Add CostCenterNumber parameter and change logic as per SA      
2.         06-June-2025            Brijesh                    Pfizer dashboard issue resolved

----------------------------------------------------------------------------------------------------      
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
@SortBy BIT = 0 --Asc=0 ,desc=1        
,@SearchText VARCHAR(150)='""'        
,@FilterText VARCHAR(250)=NULL        
,@CostCenterNumber VARCHAR(100) = NULL      
AS        
BEGIN        
 SET NOCOUNT ON;        
 BEGIN TRY        
  --DECLARE @tmpLocation TABLE(LocationID INT);        
  DECLARE @firstRecord INT;          
          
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
    SET @PageSize = 20;        
            END;        
  SET @firstRecord = (@PageNo - 1) * @PageSize;        
          
  IF @StartDate IS NULL OR @StartDate = ''        
   BEGIN        
    SET @StartDate = DATEADD(YEAR, -10, GETDATE());        
   END;        
        IF @EndDate IS NULL OR @EndDate = ''        
           BEGIN        
               SET @EndDate = GETDATE();        
           END;        
      
	  
   --DECLARE @PfizerID INT=0  
   -- select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1; 
 
          
    ;WITH CTE AS(        
     select  DISTINCT        
                    MS.MultipleSelectionID,        
                    CMs.ClientName,        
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
                    ActionTakenDate = ms.ActionTakenDate,        
                    AM.ActionName AS CurrentAction,        
                    SubmissionStatus = HSM.HiringStatusText,        
                    ActM.DisplayUserName AS AccountManager,        
                    EPSD.ProjectStatusComment,        
                    EPSM.EmploymentProjectStatusText,        
                    ReqLocation.City + ', ' + ReqLocation.StateShortName + ' ' + ReqLocation.ZIPCode AS RequirementLocation,        
                    CONVERT(VARCHAR(15),EPSD.AnticipatedDate,101) AS AnticipatedDate,        
                    RM.ClientJobCode,        
                    HiringManagers = STUFF(        
                                          (        
                                              SELECT CONCAT('; ', CHMM.ClientHiringManagerName)        
                                              FROM [dbo].ClientHiringManagerMaster CHMM WITH (NOLOCK)        
                                                   INNER JOIN [dbo].RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID        
                                              WHERE RM.RequirementID = RHMT.RequirementID        
                                              FOR XML PATH('')        
                                          ), 1, 1, ''),        
                    HiringManagerLocations = STUFF(        
                                                  (        
                                                      SELECT CASE        
                                                                 WHEN EXISTS        
                                                      (        
                                                          SELECT 1        
                                                          FROM [dbo].ClientHiringManagerMaster aCHMM WITH (NOLOCK)        
                                                               LEFT JOIN [dbo].ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID        
                                                               LEFT JOIN [dbo].vw_SC_AddressDetail aCHADM WITH (NOLOCK) ON aCHADM.AddressID = aCHMCT.AddressID                                                                       
                                                          WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID        
                                                      )        
                                                                 THEN '; '+        
                                                      (        
                                                          SELECT ISNULL(NULLIF(CONCAT(CHCM.CityName, ' ', NULLIF(CONCAT(CHCM.StateShortName, ''), '')), ' '), '--')        
                                                          FROM [dbo].ClientHiringManagerMaster aCHMM WITH (NOLOCK)        
                                                               LEFT JOIN [dbo].ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID        
                                                               LEFT JOIN [dbo].vw_SC_AddressDetail CHCM WITH (NOLOCK) ON CHCM.AddressID = aCHMCT.AddressID        
                                                          WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID        
                                                      )        
                                                        ELSE CONCAT('; ', '--')        
                                                             END        
                                                      FROM [dbo].ClientHiringManagerMaster CHMM WITH (NOLOCK)        
               INNER JOIN [dbo].RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID        
                                                           LEFT JOIN [dbo].ClientHiringManagerContactTxn CHMCT WITH (NOLOCK) ON CHMM.ClientHiringManagerID = CHMCT.ClientHiringManagerID        
               LEFT JOIN [dbo].vw_SC_AddressDetail CHCM WITH (NOLOCK) ON CHCM.AddressID = CHMCT.AddressID        
                                                      WHERE RM.RequirementID = RHMT.RequirementID        
                                                      FOR XML PATH('')        
                                                  ), 1, 1, ''),        
                    HiringManagerDepartments = STUFF(        
                                                    (        
                                                        SELECT CASE        
                                                                   WHEN EXISTS        
                                                        (        
                                                            SELECT 1        
                                                            FROM [dbo].DepartmentMaster DM WITH (NOLOCK)        
                                                       WHERE DM.DepartmentID = CHMM.DepartmentID        
                                                        )        
                                                                   THEN '; '+        
                                                        (        
                                                            SELECT DM.DepartmentName        
                                                            FROM [dbo].DepartmentMaster DM WITH (NOLOCK)        
                                                            WHERE DM.DepartmentID = CHMM.DepartmentID        
                                                        )        
                                                                   ELSE CONCAT('; ', '--')        
                                                               END        
                                                        FROM [dbo].ClientHiringManagerMaster CHMM WITH (NOLOCK)        
                                                             INNER JOIN [dbo].RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID        
                                                        WHERE RM.RequirementID = RHMT.RequirementID        
                                                        FOR XML PATH('')        
                                                    ), 1, 1, '')        
                            
     ,RST.StatusID        
             
     ,enddate.EEDate        
     ,E.ModifiedDate        
     ,E.CreatedDate as EmpCreatedDate        
     ,OAM.OfferAcceptedEndDate        
     ,OAM.OfferAcceptedStartDate        
     ,EPSD.EmploymentProjectStatusMasterID        
     ,RM.CostCenterNumber        
     ,RM.DepartmentID   
	 ,DPT.DepartmentName as JobDepartment
     ,ReqLocation.StateID        
     ,RM.ClientID        
     ,SS.ActionID        
     ,ms.ActionTaken        
     ,oam.HiringStatusID        
     ,E.EmploymentStartDate        
     ,OAM.ContractTypeID        
     ,CM.EmployeeSID        
     ,'' AS TransferredToRequirementCode        
     ,'' AS TransferredReqDtlCreatedDate        
                    ,0 AS TransferredToRequirementID        
     ,SubmittedBy = SubUM.DisplayUserName        
     ,Location=CLoc.BaseAddress         
   FROM dbo.Selection AS S WITH (NOLOCK)        
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID        
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID                         
      LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=S.SelectionID AND subMS.ActionTaken=3        
      LEFT JOIN UserMaster SubUM WITH (NOLOCK) ON SubUM.UserID = subMS.UserID           
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID        
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID        
      INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID        
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID        
      LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID        
      LEFT JOIN vw_SC_AddressDetail CLoc WITH (NOLOCK) ON CCTX.AddressID = CLoc.AddressID        
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID        
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID        
      INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID        
                  INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID = RM.ClientID        
		left JOIN DepartmentMaster DPT WITH (NOLOCK) ON DPT.DepartmentID = RM.DepartmentID        

       INNER JOIN ActionMaster AM WITH (NOLOCK) ON SS.ActionID = AM.ActionID        
                  LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON Rvm.RequirementID = RM.RequirementID        
                  LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID = rvm.ClientContactTxnID                         
                  LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID --LEFT JOIN  UserMaster RC WITH (NOLOCK) on RC.UserID=RUt.ResourceCoordinator        
                  LEFT OUTER JOIN UserMaster ActM WITH (NOLOCK) ON ActM.UserID = RUt.AccountManager        
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID        
                  LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID                          
                  LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID                          
                  LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID        
                  LEFT OUTER JOIN        
     (        
      SELECT EmploymentOATXNID,        
       EmploymentExpectedEndDate AS EEDate,        
       ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank        
      FROM EmploymentEnd        
     ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID        
         AND enddate.destrank = 1        
      LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID        
      LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID                 
    WHERE ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))              
     AND RM.CompanyID = @CompanyID                             
        and RM.ClientID = @ClientID     
	 AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))        
     AND EPSD.EmploymentProjectStatusMasterID IN(1,16) AND OAM.HiringStatusID = 2 AND ss.ActionID = 7        
                    AND RST.StatusID <> 10        
     AND (((CAST(ISNULL(e.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE)        
     AND (CAST(ISNULL(EPSD.AnticipatedDate, ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, OAM.OfferAcceptedEndDate))) AS DATE)) >= CAST(@StartDate AS DATE))        
      OR (CAST(ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS DATE)         
      BETWEEN CAST(ISNULL(@StartDate, ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) AS DATE)         
       AND CAST(ISNULL(@EndDate, ISNULL(e.EmploymentStartDate, OAM.OfferAcceptedStartDate)) AS DATE)))        
            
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
   AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND
   RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))        
     AND ((@LocationID IS NOT NULL      
                  AND ReqLocation.StateID IN      
                  (      
     SELECT CAST(Data AS INT)      
                    FROM dbo.Split(@LocationID, ',')      
                  )) OR (@LocationID IS NULL AND 1 = 1))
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
   ,CASE         
    WHEN @OrderBy = 'SubmissionStatus'        
     AND @SortBy = 0        
     THEN SubmissionStatus        
    END ASC        
   ,CASE         
    WHEN @OrderBy = 'SubmissionStatus'        
     AND @SortBy = 1        
     THEN SubmissionStatus        
    END DESC        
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
 END CATCH        
        
 SET NOCOUNT OFF;        
END

GO

