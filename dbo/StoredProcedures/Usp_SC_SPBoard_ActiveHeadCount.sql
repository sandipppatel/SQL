
CREATE PROCEDURE[dbo].[Usp_SC_SPBoard_ActiveHeadCount]           
/*           
Author  : Haresh Kyada           
Created On : 12 DEC 2024           
Description : Active Head consultants list fetched for displaying. (Employement On Borading Status) details       
EXEC Usp_SC_SPBoard_ActiveHeadCount 1, 10, '2025-05-04', '2025-05-10', 1, 14
EXEC Usp_SC_SPBoard_ActiveHeadCount 1, 10, '2025-11-01', '2025-11-28', 1, 1
 ----------------------------------------------
 Change History
 Srno		ChangedDate			Changed By				DESC
 1			24-Jun-2025			Sandip Patel.			Date Range condition is updated. and Commented the unwanted code.
 
DECLARE
*/  
@PageNo INT = 1           
,@PageSize INT = 10     
,@StartDate datetime = NULL ---  '2025-05-04'     
,@EndDate datetime   = NULL --- '2025-05-10'     
,@IsActiveHeadCount int = 1     
,@CompanyID INT  = 1  
AS           
BEGIN           
 BEGIN TRY           
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED           
  SET NOCOUNT ON           
         
  IF @PageSize IS NULL           
   BEGIN           
    SET @PageSize = 10           
   END           
             
  DECLARE @firstRecord INT           
  SET @firstRecord = (@pageNo - 1) * @pageSize            
  IF Object_ID('tempdb.dbo.#AHeadList') IS NOT NULL
  BEGIN
	DROP TABLE dbo.#AHeadList
  END
 
  SELECT vwoa.RequirementID, 
			vwoa.CandidateId, 
			vwoa.SelectionID, 
			vwoa.MultipleSelectionID, 
			ActionTaken, 
			HiringStatusID,
			SubmissionByUserID,
			ActionTakenDate,
			Count(1) Over() TotalCount  
		INTO dbo.#AHeadList
  FROM [dbo].[VW_ActiveHeadCount] vwoa WITH(NOLOCK)        
   WHERE ((@IsActiveHeadCount = 1 and 1 = 1
				AND  ((( vwoa.CompanyID = 1 and EmploymentProjectStatusMasterID in (1,10,11) ))  
					OR (vwoa.CompanyID  = 14 and EmploymentProjectStatusMasterID in (1,16)))   
		) OR (@IsActiveHeadCount > 1 and      
		(    
					 (    
					 CAST(vwoa.EmploymentStartDate AS DATE) <= CAST(@StartDate AS DATE)    
					  AND CAST(vwoa.EEDate AS DATE) >= CAST(@EndDate AS DATE)    
					 ) 
					 OR (    
						(CAST(vwoa.EmploymentStartDate AS DATE) Between CAST(@StartDate AS DATE)    
								and CAST(@EndDate AS DATE))
					 OR
						(CAST(vwoa.EEDate AS DATE) Between CAST( @StartDate AS DATE)    
								and CAST(@EndDate AS DATE))
					 )    
					)
				
        
	   ))        
   AND vwoa.CompanyID = @CompanyID  
          
  ORDER BY vwoa.MultipleSelectionID ASC         
    Offset @firstRecord ROWS         
   FETCH NEXT @pageSize ROWS only OPTION(RECOMPILE);
   
  
 --SELECT * from dbo.#AHeadList


  SELECT            
   ROW_NUMBER() OVER (ORDER BY vwoa.SelectionID) AS RecordNo           
    ,RM.RequirementID               
    ,CL.ClientName           
    ,ISNULL(cct.ClientContactName,'--') as ClientContactName           
    ,ISNULL(cct.ContactNumber,'') as ContactNumber           
    ,RM.RequirementCode           
    ,REQAD.BaseAddress as RequirementLocation               
    ,JTM.JobTitleText           
               
    ,CM.CandidateID           
    ,ISNULL(FirstName,'') as FirstName           
    ,ISNULL(LastName,'') as LastName           
    ,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.EMAIL)AS CandidateName           
    ,CM.Email           
    ,CM.Home           
    ,CM.Mobile           
    ,CM.Fax           
    ,CM.Work           
    ,CM.WorkExt           
    ,Ad.BaseAddress as CandidateLocation           
    ,CGM.CategoryName           
           
    ,AM.ActionName as CurrentAction           
    ,CONVERT(VARCHAR(12), vwoa.ActionTakenDate,101)as ActionTakenDate           
    ,UMsub.DisplayUserName           
           
    ,HSM.HiringStatusText            
    ,UMAM.DisplayUserName as 'AccountManager'           
    ,UMSDM.DisplayUserName as ServiceDeliveryManager           
    ,UMBDM.DisplayUserName as BusinessDevelopmentManager          
    ,pnm.PortalNameText           
    ,vwoa.HiringStatusID           
    --,nullif(RFNHM.ReasonForNotHiredText,'')+ ' : '+            
    ,null Comments           
    --,vwoa.Comment as Comment           
    ,null ReasonForNotHiredID           
    ,null OfferAcceptedStartDate           
    ,null OfferAcceptedEndDate           
    ,null OfferAcceptedID           
    ,null OfferAcceptedTXNID           
    --,Cl.ClientAccountTypeID           
    ,TotalCount           
    ,vwoa.ActionTakenDate as OfferReceivedStartDate           
           
    ,null OnBoardingStatusID           
    ,null OnBoardingStatusDate          
    --,CL.BackGroundCheckUrl           
    --,CL.DrugTestCheckUrl            
    ,null UserID           
    ,null as OnBoardingExecutive           
    ,null as OnBoardingStatusText           
    ,null as PayRateToCandidate           
    ,null as BillRateFromClient           
    ,null DayToClear ,           
     NULL JobTypeID,            
     ST.StatusName            
  FROM 
  dbo.#AHeadList vwoa WITH(NOLOCK)        
   INNER JOIN ActionMaster AM WITH (NOLOCK) on vwoa.ActionTaken = AM.ActionID           
   INNER JOIN CandidateMaster CM WITH (NOLOCK) on vwoa.CandidateID = CM.CandidateID           
   LEFT JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = vwoa.HiringStatusID           
           
   INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=vwoa.RequirementID           
   LEFT JOIN RequirementuserTxn RUT WITH(NOLOCK) ON RUT.RequirementID=RM.RequirementID           
   LEFT JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID=vwoa.RequirementID           
   INNER JOIN StatusMaster ST WITH(NOLOCK) ON RST.StatusID=ST.StatusID           
   LEFT JOIN  UserMaster UMAM WITH (NOLOCK) on UMAM.UserID = RUT.AccountManager           
   LEFT JOIN UserMaster UMSDM WITH (NOLOCK)on UMSDM.UserID = RUT.SDMID           
   LEFT JOIN ClientMaster CL WITH (NOLOCK)on CL.ClientID = RM.ClientID           
   LEFT JOIN CategoryMaster CGM WITH (NOLOCK)on CGM.CategoryID = RM.CategoryID           
              
   LEFT JOIN  CandidatePortal cp WITH (NOLOCK) on cp.CandidateID = CM.CandidateID           
   LEFT JOIN  PortalNameMaster pnm WITH (NOLOCK) on pnm.PortalNameID = Cp.PortalNameID           
           
    LEFT JOIN        
  (Select top 1 CCTX1.CandidateID, Ad.BaseAddress  from CandidateContactTxn CCTX1        
   WITH (NOLOCK) LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID = CCTX1.AddressID       
   Order by CandidateContactTxnID desc       
  )Ad ON  Ad.CandidateID = CM.CandidateID        
       
   LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) on JTM.JobTitleID = RM.JobTitleID           
   LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) on Rvm.RequirementID = RM.RequirementID           
   LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) on cct.ClientContactTxnID = rvm.ClientContactTxnID           
   LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID            
   LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID = RL.AddressID           
           
   LEFT JOIN  RequirementBusinessDevelopmentManagerUserTxn txnBDM WITH (NOLOCK) on txnBDM.RequirementID = RM.RequirementID           
   LEFT JOIN UserMaster UMBDM WITH (NOLOCK)on UMBDM.UserID=txnBDM.BDMUserID           
           
   LEFT JOIN UserMaster UMsub WITH (NOLOCK) ON UMsub.UserID = vwoa.SubmissionByUserID           
           
    
  
   --WHERE CAST(ActionTakenDate as date) between CAST( @startdate as date) and CAST( @enddate as date)         
           
  ORDER BY vwoa.MultipleSelectionID asc         
          
           
  SET NOCOUNT OFF           
 END TRY           
           
 BEGIN CATCH           
  EXEC uspErrorHandling           
 END CATCH;           
END

GO

