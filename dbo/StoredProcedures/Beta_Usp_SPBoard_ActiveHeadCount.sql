CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_ActiveHeadCount]         
/*         
Author  : Sandip Patel.         
Created On : 06/14/2022         
Description : Active Head consultants list fetched for displaying. (Employement On Borading Status) details     
*/    
/*
S.NO           Name              Description
1            Srishti Gaur       Updated the data type of IsActiveHeadCount to int from bit
*/  
@PageNo INT = 1         
,@PageSize INT = 10   
,@StartDate datetime = null   
,@EndDate datetime = null   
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
    ,count(1) over() AS TotalCount         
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
     ST.StatusName -- added By Sweta Rana Request From Bhavin         
         
         
  FROM [dbo].[VW_ActiveHeadCount] vwoa WITH(NOLOCK)      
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
         
   WHERE ((@IsActiveHeadCount = 1 and 1=1) OR (@IsActiveHeadCount > 1 and    
    (   
     (   
     CONVERT(VARCHAR(6),vwoa.EmploymentStartDate,12) <= CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)   
      AND CONVERT(VARCHAR(6),vwoa.EEDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12)   
     ) OR (   
     CONVERT(VARCHAR(6),vwoa.EmploymentStartDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)   
      AND CONVERT(VARCHAR(6),vwoa.EmploymentStartDate,12) <= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12)   
     )   
    )   
    AND (   
      (   
      CONVERT(VARCHAR(6),vwoa.EEDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12)   
      ) AND vwoa.EmploymentProjectStatusMasterID  not in (3)   
     )   
    
      
   ))
   AND vwoa.CompanyID = @CompanyID
   --WHERE CAST(ActionTakenDate as date) between CAST( @startdate as date) and CAST( @enddate as date)       
         
  ORDER BY vwoa.MultipleSelectionID ASC       
    --Offset @firstRecord ROWS       
   --FETCH NEXT @pageSize ROWS only OPTION(RECOMPILE);      
         
  SET NOCOUNT OFF         
 END TRY         
         
 BEGIN CATCH         
  EXEC uspErrorHandling         
 END CATCH;         
END

GO

