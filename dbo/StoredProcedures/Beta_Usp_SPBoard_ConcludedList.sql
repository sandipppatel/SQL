CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_ConcludedList]       
/*      
Author  : Nehal      
Created On : 06/19/2022      
Description : SPBoard Concluded details...............   
Update History:-    
Srno. UpdateBy   UpdatedOn   Comment    
1.  Srishti Gaur   6-June-2025   uncommented the condition AND RST.StatusID not in (5,7,8,10,12,13,14,15)  for mismatch issue  
*/      
@PageNo INT = 1      
,@PageSize INT = 10      
,@StartDate DATETIME = NULL      
,@EndDate DATETIME = NULL      
,@FilterBy INT=1      
,@udtAllREQparam [dbo].[AllRequirementIDsType] READONLY      
AS      
BEGIN      
 BEGIN TRY      
  SET NOCOUNT ON      
      
  IF @PageSize IS NULL      
   BEGIN      
    SET @PageSize = 10      
   END      
  DECLARE @firstRecord INT      
  SET @firstRecord = (@pageNo - 1) * @pageSize       
      
  SET @EndDate=DATEADD(ms, 86399997,@EndDate)      
  IF @StartDate IS NULL      
   BEGIN      
    SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))      
   END      
      
  IF @EndDate IS NULL      
   BEGIN      
    SET @EndDate = GETDATE()      
   END;      
      
     IF @PageSize IS NULL          
   BEGIN          
    SET @PageSize = 10          
   END          
            
     
    
  CREATE Table #TempClientAccountRequirment_ForC(      
    RequirementID int,       
    AccountManager int,       
    SDMID int      
    )      
        
  INSERT INTO #TempClientAccountRequirment_ForC      
    SELECT distinct rm.RequirementID      
     ,RT.AccountManager      
     ,RT.SDMID      
    FROM @udtAllREQparam RMI      
    INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = RMI.RequirementID      
      INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID      
      --For Filters--      
     LEFT JOIN CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID=RM.CategoryID      
     LEFT JOIN RequirementUserTxn RT WITH(NOLOCK) ON RT.RequirementID=RM.RequirementID      
     LEFT JOIN RequirementAssignTxn RAT WITH(NOLOCK) ON RAT.RequirementID=RM.RequirementID      
      
  CREATE NONCLUSTERED INDEX [IX_#TempClientAccountRequirment_ForC]      
    ON #TempClientAccountRequirment_ForC ([RequirementID])      
        
  SELECT       
    ROW_NUMBER() OVER (ORDER BY vwc.SelectionID) AS RecordNo      
   ,vwc.RequirementID      
   ,CLM.ClientName      
   ,ISNULL(CCT.ClientContactName,'--') as ClientContactName      
   ,ISNULL(CCT.ContactNumber,'') as ContactNumber      
   ,vwc.RequirementCode      
   ,REQAD.BaseAddress as RequirementLocation      
   ,JTM.JobTitleText      
      
   ,CM.CandidateID      
   ,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.EMAIL)AS CandidateName      
   ,CM.Email      
   ,CM.Home      
   ,CM.Mobile      
   ,CM.Fax      
   ,CM.Work      
   ,CM.WorkExt      
   ,Ad.BaseAddress as CandidateLocation      
      
   ,ATM.ActionName as CurrentAction      
   ,UMsub.DisplayUserName      
   ,vwc.HiringStatusText      
   ,UMAM.DisplayUserName as AccountManager      
   ,UMSDM.DisplayUserName as ServiceDeliveryManager      
   ,UMBDM.DisplayUserName as BusinessDevelopmentManager      
      
   ,CONVERT(VARCHAR(12),vwc.ActionTakenDate,101)as ActionTakenDate      
   ,vwc.EmploymentProjectStatusText      
   ,vwc.ProjectStatusComment      
  ,count(1) over() AS TotalCount          
  FROM [dbo].[VW_Concluded] vwc      
   INNER JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = vwc.ClientID      
   LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = vwc.RequirementID      
   LEFT JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID      
   LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = vwc.RequirementID       
   LEFT JOIN Beta_vw_AddressDetail REQAD ON REQAD.AddressID = RL.AddressID      
   INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = vwc.JobTitleID      
   INNER JOIN CandidateMaster CM WITH(NOLOCK)ON CM.CandidateID = vwc.CandidateID      
    LEFT JOIN       
   (Select top 1 CCTX1.CandidateID, Ad.BaseAddress  from CandidateContactTxn CCTX1       
    WITH (NOLOCK) LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID = CCTX1.AddressID      
    Order by CandidateContactTxnID desc      
   )Ad ON  Ad.CandidateID = CM.CandidateID       
   INNER JOIN ActionMaster ATM WITH (NOLOCK) ON vwc.ForCurrentAction = ATM.ActionID      
   LEFT JOIN UserMaster UMsub WITH (NOLOCK) ON UMsub.UserID = vwc.SubmissionByUserID      
   INNER JOIN #TempClientAccountRequirment_ForC TCAR ON TCAR.RequirementID = vwc.RequirementID      
   LEFT JOIN UserMaster UMAM WITH (NOLOCK) ON UMAM.UserID = TCAR.AccountManager      
   LEFT JOIN UserMaster UMSDM WITH (NOLOCK) ON UMSDM.UserID = TCAR.SDMID      
   LEFT JOIN  RequirementBusinessDevelopmentManagerUserTxn txnBDM WITH (NOLOCK) ON txnBDM.RequirementID = vwc.RequirementID      
   LEFT JOIN UserMaster UMBDM WITH (NOLOCK) ON UMBDM.UserID = txnBDM.BDMUserID      
   INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = vwc.RequirementID       
  WHERE       
   vwc.EmploymentProjectStatusMasterID NOT IN (1,10,11)      
  AND (vwc.ActionTakenDate BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE))       
  AND ( (@FilterBy=1 AND 1=1)      
   OR (@FilterBy=2 and vwc.EmploymentProjectStatusMasterID in(2,3,4,5,6,7))      
   OR (@FilterBy=3 and vwc.EmploymentProjectStatusMasterID in(8))      
   OR (@FilterBy=4 and vwc.EmploymentProjectStatusMasterID in(9))      
   OR (@FilterBy=5 and vwc.EmploymentProjectStatusMasterID in(12))      
   OR (@FilterBy=6 and vwc.EmploymentProjectStatusMasterID in(6))      
   )      
  AND RST.StatusID not in (5,7,8,10,12,13,14,15)      
  ORDER BY vwc.SelectionID DESC     
  Offset @firstRecord rows        
  FETCH NEXT @pageSize rows ONLY        
  OPTION (RECOMPILE);          
  DROP TABLE #TempClientAccountRequirment_ForC      
        
  SET NOCOUNT OFF      
 END TRY      
      
 BEGIN CATCH      
  EXEC uspErrorHandling      
 END CATCH;      
END

GO

