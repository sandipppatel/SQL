CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_InProgressList]     
/*        
Author  : Nehal        
Created On : 06/14/2022        
Description : SPBoard InProgress (Employement On Borading Status) details...............        
     This will handle tile details of Offer Accepted, On Boarding, Hired and Negative Start in Admin         
*/        
/*        
SrNo.      UpdatedDate       UpdatedBy        Description        
  1.       08-Aug-2023       Sweta Rana   Added RequirementStatus in select , urgent request from bhavin       
  2.    25-July-2024      Srishti Gaur  Added a condition IsOnBoarding --CABID:10555      
  3.    15 MAY 2025      Haresh Kyada  Paging added  
  4.    26 MAY 2025      Brijesh        Offer accepted count mismatch issue resolved  
  5.    23 June 2025      Brijesh       Added   @ReasonForNotHiredID
*/       
@PageNo INT = 1        
 ,@PageSize INT = 10        
 ,@StartDate DATETIME = '2024-07-21'        
 ,@EndDate DATETIME = '2024-07-27'      
 ,@HiringStatusID INT = 0       
 ,@IsOnBoarding INT = 0       
 ,@udtAllREQparam [dbo].[AllRequirementIDsType] READONLY ,
 @ReasonForNotHiredID INT = 0
AS        
BEGIN        
 BEGIN TRY        
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED        
  SET NOCOUNT ON        
          
  DECLARE @IsOnBoardingBit bit=0        
  If(@IsOnBoarding=1)        
   SET @IsOnBoardingBit =1        
        
  CREATE Table #TempClientAccountRequirmentForInPrg(        
  RequirementID int,         
  RequirementCode varchar(max),         
  CategoryName varchar(max),         
  ClientName varchar(max),         
  JobTitleID int,        
  AccountManager int,         
  SDMID int,StatusID INT)        
        
  INSERT INTO #TempClientAccountRequirmentForInPrg        
    SELECT distinct RM.RequirementID as RequirementID        
     , RM.RequirementCode as RequirementCode        
     , CM.CategoryName as CategoryName        
     , CLIENT.ClientName as ClientName        
     , RM.JobTitleID as JobTitleID        
     , RT.AccountManager as AccountManager        
     , RT.SDMID as SDMID    
  , RST.StatusID  
     FROM  @udtAllREQparam RMI       
      INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = RMI.RequirementID    
      INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID        
      --For Filters--        
     LEFT JOIN CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID=RM.CategoryID        
     LEFT JOIN RequirementUserTxn RT WITH(NOLOCK) ON RT.RequirementID=RM.RequirementID        
     LEFT JOIN RequirementAssignTxn RAT WITH(NOLOCK) ON RAT.RequirementID=RM.RequirementID        
     INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID         
    --Where RST.StatusID not in (5,7,8,10,12,13,14,15)         
        
  CREATE NONCLUSTERED INDEX [IX_#TempClientAccountRequirment_ForInPrg]        
    ON #TempClientAccountRequirmentForInPrg ([RequirementID])        
        
  SET @EndDate=DATEADD(ms, 86399997,@EndDate)        
  IF @PageSize IS NULL        
   BEGIN        
    SET @PageSize = 10        
   END        
          
  DECLARE @firstRecord INT        
  SET @firstRecord = (@pageNo - 1) * @pageSize         
            
  IF @StartDate IS NULL        
   BEGIN        
    SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))        
   END        
        
  IF @EndDate IS NULL        
   BEGIN        
    SET @EndDate = GETDATE()        
   END        
      
        
        
  IF @HiringStatusID = 0  and @IsOnBoarding   = 0        
  BEGIN      
  SELECT         
   ROW_NUMBER() OVER (ORDER BY vwoa.SelectionID) AS RecordNo        
    ,CAR.RequirementID            
    ,CAR.ClientName        
    ,ISNULL(cct.ClientContactName,'--') as ClientContactName        
    ,ISNULL(cct.ContactNumber,'') as ContactNumber        
    ,CAR.RequirementCode        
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
    ,CAR.CategoryName        
        
    ,AM.ActionName as CurrentAction        
    ,CONVERT(VARCHAR(12), vwoa.ActionTakenDate,101)as ActionTakenDate        
    ,UMsub.DisplayUserName        
        
    ,null HiringStatusText         
    ,UMAM.DisplayUserName as 'AccountManager'        
    ,UMSDM.DisplayUserName as ServiceDeliveryManager        
    ,UMBDM.DisplayUserName as BusinessDevelopmentManager       
    ,pnm.PortalNameText        
    ,@HiringStatusID as HiringStatusID        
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
     vwoa.JobTypeID,         
     ST.StatusName -- added By Sweta Rana Request From Bhavin        
        
        
  FROM [dbo].[VW_OfferAccepted] vwoa        
   INNER JOIN ActionMaster AM WITH (NOLOCK) on vwoa.ActionID = AM.ActionID        
   INNER JOIN CandidateMaster CM WITH (NOLOCK) on vwoa.CandidateID = CM.CandidateID        
        
   INNER JOIN #TempClientAccountRequirmentForInPrg CAR WITH(NOLOCK) ON CAR.RequirementID = vwoa.RequirementID        
   INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID=CAR.RequirementID        
   INNER JOIN StatusMaster ST WITH(NOLOCK) ON RST.StatusID=ST.StatusID        
   LEFT JOIN  UserMaster UMAM WITH (NOLOCK) on UMAM.UserID = CAR.AccountManager        
   LEFT JOIN UserMaster UMSDM WITH (NOLOCK)on UMSDM.UserID = CAR.SDMID        
   OUTER APPLY (
    SELECT TOP 1 PortalNameID 
    FROM CandidatePortal cp WITH (NOLOCK) 
    WHERE cp.CandidateID = CM.CandidateID
	) cp
   LEFT JOIN  PortalNameMaster pnm WITH (NOLOCK) on pnm.PortalNameID = Cp.PortalNameID        
 LEFT JOIN     
  (Select top 1 CCTX1.CandidateID, Ad.BaseAddress  from CandidateContactTxn CCTX1     
   WITH (NOLOCK) LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID = CCTX1.AddressID    
   Order by CandidateContactTxnID desc    
  )Ad ON  Ad.CandidateID = CM.CandidateID         
        
   LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) on JTM.JobTitleID = CAR.JobTitleID        
   LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) on Rvm.RequirementID = CAR.RequirementID        
   LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) on cct.ClientContactTxnID = rvm.ClientContactTxnID        
   LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = CAR.RequirementID         
   LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID = RL.AddressID        
        
   LEFT JOIN  RequirementBusinessDevelopmentManagerUserTxn txnBDM WITH (NOLOCK) on txnBDM.RequirementID = CAR.RequirementID        
   LEFT JOIN UserMaster UMBDM WITH (NOLOCK)on UMBDM.UserID=txnBDM.BDMUserID        
        
   LEFT JOIN UserMaster UMsub WITH (NOLOCK) ON UMsub.UserID = vwoa.SubmissionByUserID        
        
          
   --end of onhold days subtract from dayto clear        
   LEFT JOIN JobTypeMaster JT WITH(NOLOCK) ON vwoa.JobTypeID = JT.JobTypeID        
        
         
   WHERE      
   CAST(ActionTakenDate as date) between CAST( @startdate as date) and CAST( @enddate as date)     
   --AND CAR.StatusID not in (5,7,8,10,12,13,14,15)    
    ORDER BY vwoa.SelectionID DESC Offset @firstRecord rows      
  FETCH NEXT @pageSize rows ONLY      
  OPTION (RECOMPILE);        
      
  END     
  ELSE  IF @HiringStatusID = 2  and @IsOnBoarding   = 0        
  BEGIN      
  SELECT         
   ROW_NUMBER() OVER (ORDER BY vwoa.SelectionID) AS RecordNo        
    ,CAR.RequirementID            
    ,CAR.ClientName        
    ,ISNULL(cct.ClientContactName,'--') as ClientContactName        
    ,ISNULL(cct.ContactNumber,'') as ContactNumber        
    ,CAR.RequirementCode        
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
    ,CAR.CategoryName        
        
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
    ,vwoa.SelectionID    
    ,vwoa.OfferAcceptedID    
 ,vwoa.AssociateOID    
  FROM [dbo].[VW_Hired] vwoa        
   INNER JOIN ActionMaster AM WITH (NOLOCK) on vwoa.ActionTaken = AM.ActionID        
   INNER JOIN CandidateMaster CM WITH (NOLOCK) on vwoa.CandidateID = CM.CandidateID        
   INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = vwoa.HiringStatusID        
        
   INNER JOIN #TempClientAccountRequirmentForInPrg CAR WITH(NOLOCK) ON CAR.RequirementID = vwoa.RequirementID        
   INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID=CAR.RequirementID        
   INNER JOIN StatusMaster ST WITH(NOLOCK) ON RST.StatusID=ST.StatusID        
   LEFT JOIN  UserMaster UMAM WITH (NOLOCK) on UMAM.UserID = CAR.AccountManager        
   LEFT JOIN UserMaster UMSDM WITH (NOLOCK)on UMSDM.UserID = CAR.SDMID        
           
    OUTER APPLY (
    SELECT TOP 1 PortalNameID 
    FROM CandidatePortal cp WITH (NOLOCK) 
    WHERE cp.CandidateID = CM.CandidateID
	) cp        
   LEFT JOIN  PortalNameMaster pnm WITH (NOLOCK) on pnm.PortalNameID = Cp.PortalNameID        
 LEFT JOIN     
  (Select top 1 CCTX1.CandidateID, Ad.BaseAddress  from CandidateContactTxn CCTX1     
   WITH (NOLOCK) LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID = CCTX1.AddressID    
   Order by CandidateContactTxnID desc    
  )Ad ON  Ad.CandidateID = CM.CandidateID     
        
   LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) on JTM.JobTitleID = CAR.JobTitleID        
   LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) on Rvm.RequirementID = CAR.RequirementID        
   LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) on cct.ClientContactTxnID = rvm.ClientContactTxnID        
   LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = CAR.RequirementID         
   LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID = RL.AddressID        
        
   LEFT JOIN  RequirementBusinessDevelopmentManagerUserTxn txnBDM WITH (NOLOCK) on txnBDM.RequirementID = CAR.RequirementID        
   LEFT JOIN UserMaster UMBDM WITH (NOLOCK)on UMBDM.UserID=txnBDM.BDMUserID        
        
   LEFT JOIN UserMaster UMsub WITH (NOLOCK) ON UMsub.UserID = vwoa.SubmissionByUserID        
        
           
   WHERE      
   CAST(ActionTakenDate as date) between CAST( @startdate as date) and CAST( @enddate as date)      
      ORDER BY vwoa.SelectionID DESC Offset @firstRecord rows      
  FETCH NEXT @pageSize rows ONLY      
  OPTION (RECOMPILE);        
      
  END      
  ELSE IF @HiringStatusID = 3    
  BEGIN      
      
  SELECT         
     ROW_NUMBER() OVER (ORDER BY vwoa.SelectionID) AS RecordNo        
    ,CAR.RequirementID            
    ,CAR.ClientName        
    ,ISNULL(cct.ClientContactName,'--') as ClientContactName        
    ,ISNULL(cct.ContactNumber,'') as ContactNumber        
    ,CAR.RequirementCode        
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
    ,CAR.CategoryName        
        
    ,AM.ActionName as CurrentAction        
    ,CONVERT(VARCHAR(12), vwoa.ActionTakenDate,101)as ActionTakenDate        
    ,UMsub.DisplayUserName        
        
    ,hsm.HiringStatusText         
    ,UMAM.DisplayUserName as 'AccountManager'        
    ,UMSDM.DisplayUserName as ServiceDeliveryManager        
    ,UMBDM.DisplayUserName as BusinessDevelopmentManager        
    ,pnm.PortalNameText        
    ,@HiringStatusID as HiringStatusID        
    ,CASE WHEN (RFNHM.ReasonForNotHiredText IS NULL OR RFNHM.ReasonForNotHiredText = '')        
     THEN vwoa.Comment         
     ELSE RFNHM.ReasonForNotHiredText +' : ' + vwoa.Comment         
    END AS Comments            
    ,vwoa.ReasonForNotHiredID        
    ,OAM.OfferAcceptedStartDate        
    ,OAM.OfferAcceptedEndDate        
    ,OAM.OfferAcceptedID        
    ,OAT.OfferAcceptedTXNID    
    ,count(1) over() AS TotalCount       
         
    ,vwoa.ActionTakenByUserID UserID        
          
       
  ,0 AS DayToClear ,        
     --vwoa.JobTypeID,         
     ST.StatusName -- added By Sweta Rana Request From Bhavin        
     ,vwoa.SelectionID    
  ,ADPO.AssociateOID    
        
  FROM [dbo].[VW_NotHired] vwoa        
   INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = vwoa.HiringStatusID        
   INNER JOIN ActionMaster AM WITH (NOLOCK) on vwoa.ActionTaken = AM.ActionID        
   INNER JOIN CandidateMaster CM WITH (NOLOCK) on vwoa.CandidateID = CM.CandidateID        
        
   INNER JOIN #TempClientAccountRequirmentForInPrg CAR WITH(NOLOCK) ON CAR.RequirementID = vwoa.RequirementID        
   INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID=CAR.RequirementID        
   INNER JOIN StatusMaster ST WITH(NOLOCK) ON RST.StatusID=ST.StatusID        
   LEFT JOIN  UserMaster UMAM WITH (NOLOCK) on UMAM.UserID = CAR.AccountManager        
   LEFT JOIN UserMaster UMSDM WITH (NOLOCK)on UMSDM.UserID = CAR.SDMID        
           
    OUTER APPLY (
    SELECT TOP 1 PortalNameID 
    FROM CandidatePortal cp WITH (NOLOCK) 
    WHERE cp.CandidateID = CM.CandidateID
	) cp       
   LEFT JOIN  PortalNameMaster pnm WITH (NOLOCK) on pnm.PortalNameID = Cp.PortalNameID        
 LEFT JOIN     
  (Select top 1 CCTX1.CandidateID, Ad.BaseAddress  from CandidateContactTxn CCTX1     
   WITH (NOLOCK) LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID = CCTX1.AddressID    
   Order by CandidateContactTxnID desc    
  )Ad ON  Ad.CandidateID = CM.CandidateID      
        
   LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) on JTM.JobTitleID = CAR.JobTitleID        
   LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) on Rvm.RequirementID = CAR.RequirementID        
   LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) on cct.ClientContactTxnID = rvm.ClientContactTxnID        
   LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = CAR.RequirementID         
   LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID = RL.AddressID        
        
   LEFT JOIN  RequirementBusinessDevelopmentManagerUserTxn txnBDM WITH (NOLOCK) on txnBDM.RequirementID = CAR.RequirementID        
   LEFT JOIN UserMaster UMBDM WITH (NOLOCK)on UMBDM.UserID=txnBDM.BDMUserID        
        
   LEFT JOIN UserMaster UMsub WITH (NOLOCK) ON UMsub.UserID = vwoa.SubmissionByUserID        
        
   LEFT JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = vwoa.OfferAcceptedID    
   LEFT JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID    
   LEFT OUTER JOIN OnboardProcessToAdpTxn ADPO WITH(NOLOCK) ON ADPO.OfferAcceptedID=OAT.OfferAcceptedID    
   LEFT JOIN ReasonForNotHiredMaster RFNHM WITH (NOLOCK) on  RFNHM.ReasonForNotHiredID = vwoa.ReasonForNotHiredID        
           
        
   LEFT JOIN  OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON  OBET.OfferAcceptedID = vwoa.OfferAcceptedID        
   LEFT JOIN  UserMaster OBETUM WITH(NOLOCK) ON  OBET.UserID = OBETUM.UserID        
        
      
    
   WHERE  vwoa.HiringStatusID = 3         
  AND  vwoa.ActionTakenDate BETWEEN  @StartDate AND @EndDate 
 AND ((@ReasonForNotHiredID > 0 AND RFNHM.ReasonForNotHiredID = @ReasonForNotHiredID)  
	OR (@ReasonForNotHiredID = 0 AND 1 = 1))

     ORDER BY vwoa.SelectionID DESC Offset @firstRecord rows      
  FETCH NEXT @pageSize rows ONLY      
  OPTION (RECOMPILE);        
        
  END      
  ELSE IF @HiringStatusID = 1         
  BEGIN      
      
  SELECT         
     ROW_NUMBER() OVER (ORDER BY vwoa.SelectionID) AS RecordNo        
    ,CAR.RequirementID            
    ,CAR.ClientName        
    ,ISNULL(cct.ClientContactName,'--') as ClientContactName        
    ,ISNULL(cct.ContactNumber,'') as ContactNumber        
    ,CAR.RequirementCode        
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
    ,CAR.CategoryName        
        
    ,AM.ActionName as CurrentAction        
    ,CONVERT(VARCHAR(12), vwoa.ActionTakenDate,101)as ActionTakenDate        
    ,UMsub.DisplayUserName        
        
    ,hsm.HiringStatusText         
    ,UMAM.DisplayUserName as 'AccountManager'        
    ,UMSDM.DisplayUserName as ServiceDeliveryManager        
    ,UMBDM.DisplayUserName as BusinessDevelopmentManager        
    ,pnm.PortalNameText        
    ,@HiringStatusID as HiringStatusID        
    --,nullif(RFNHM.ReasonForNotHiredText,'')+ ' : '+         
    ,CASE WHEN (RFNHM.ReasonForNotHiredText IS NULL OR RFNHM.ReasonForNotHiredText = '')        
     THEN vwoa.Comment         
     ELSE RFNHM.ReasonForNotHiredText +' : ' + vwoa.Comment         
    END AS Comments        
    --,vwoa.Comment as Comment        
    ,vwoa.ReasonForNotHiredID        
    ,vwoa.OfferAcceptedStartDate        
    ,vwoa.OfferAcceptedEndDate        
    ,vwoa.OfferAcceptedID        
    ,vwoa.OfferAcceptedTXNID        
    --,Cl.ClientAccountTypeID        
    ,count(1) over() AS TotalCount        
    ,OfferReceivedStartDate  = vwoa.CreatedDate        
        
    ,OBSTxn.OnBoardingStatusID        
    ,OnBoardingStatusDate=OBSTxn.ModifiedDate        
    --,CL.BackGroundCheckUrl        
    --,CL.DrugTestCheckUrl         
    ,OBET.UserID        
    ,OBETUM.DisplayUserName as OnBoardingExecutive        
    ,OBETST.OnBoardingStatusText        
 ,CAST(vwoa.PayRateToCandidate AS VARCHAR(13))   PayRateToCandidate    
    ,CAST(vwoa.BillRateFromClient AS VARCHAR(13))   BillRateFromClient        
   ,CASE WHEN OBSTxn.OnBoardingStatusID =2 THEN         
     (((DATEDIFF(dd, vwoa.CreatedDate, GETDATE()) + 0)        
       -(DATEDIFF(wk, vwoa.CreatedDate, GETDATE()) * 2)        
       -(CASE WHEN DATENAME(dw, vwoa.CreatedDate) = 'Sunday' THEN 1 ELSE 0 END)        
       -(CASE WHEN DATENAME(dw, GETDATE()) = 'Saturday' THEN 1 ELSE 0 END))        
       - ISNULL(OnHoldTotalDay,0))        
    WHEN OBSTxn.ModifiedDate IS NOT NULL THEN         
     (((DATEDIFF(dd, vwoa.CreatedDate, OBSTxn.ModifiedDate) + 0)        
       -(DATEDIFF(wk, vwoa.CreatedDate, OBSTxn.ModifiedDate) * 2)        
       -(CASE WHEN DATENAME(dw, vwoa.CreatedDate) = 'Sunday' THEN 1 ELSE 0 END)        
       -(CASE WHEN DATENAME(dw, OBSTxn.ModifiedDate) = 'Saturday' THEN 1 ELSE 0 END))        
       - ISNULL(OnHoldTotalDay,0))        
     END AS DayToClear ,        
     vwoa.JobTypeID,         
     ST.StatusName -- added By Sweta Rana Request From Bhavin        
    ,vwoa.SelectionID    
 ,ADPO.AssociateOID    
        
  FROM [dbo].[VW_OfferAccepted] vwoa        
   INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = vwoa.HiringStatusID        
   INNER JOIN ActionMaster AM WITH (NOLOCK) on vwoa.ActionID = AM.ActionID        
   INNER JOIN CandidateMaster CM WITH (NOLOCK    
) on vwoa.CandidateID = CM.CandidateID        
        
   INNER JOIN #TempClientAccountRequirmentForInPrg CAR WITH(NOLOCK) ON CAR.RequirementID = vwoa.RequirementID        
   INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID=CAR.RequirementID        
   INNER JOIN StatusMaster ST WITH(NOLOCK) ON RST.StatusID=ST.StatusID        
   LEFT JOIN  UserMaster UMAM WITH (NOLOCK) on UMAM.UserID = CAR.AccountManager        
   LEFT JOIN UserMaster UMSDM WITH (NOLOCK)on UMSDM.UserID = CAR.SDMID        
           
    OUTER APPLY (
    SELECT TOP 1 PortalNameID 
    FROM CandidatePortal cp WITH (NOLOCK) 
    WHERE cp.CandidateID = CM.CandidateID
	) cp        
   LEFT JOIN  PortalNameMaster pnm WITH (NOLOCK) on pnm.PortalNameID = Cp.PortalNameID        
 LEFT JOIN     
  (Select top 1 CCTX1.CandidateID, Ad.BaseAddress  from CandidateContactTxn CCTX1     
   WITH (NOLOCK) LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID = CCTX1.AddressID    
   Order by CandidateContactTxnID desc    
  )Ad ON  Ad.CandidateID = CM.CandidateID      
        
   LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) on JTM.JobTitleID = CAR.JobTitleID        
   LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) on Rvm.RequirementID = CAR.RequirementID        
   LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) on cct.ClientContactTxnID = rvm.ClientContactTxnID        
   LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = CAR.RequirementID         
   LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID = RL.AddressID        
        
   LEFT JOIN  RequirementBusinessDevelopmentManagerUserTxn txnBDM WITH (NOLOCK) on txnBDM.RequirementID = CAR.RequirementID        
   LEFT JOIN UserMaster UMBDM WITH (NOLOCK)on UMBDM.UserID=txnBDM.BDMUserID        
        
   LEFT JOIN UserMaster UMsub WITH (NOLOCK) ON UMsub.UserID = vwoa.SubmissionByUserID        
        
   LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = vwoa.OfferAcceptedTXNID        
   LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID        
   LEFT JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID        
   LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID        
   LEFT JOIN ReasonForNotHiredMaster RFNHM WITH (NOLOCK) on  RFNHM.ReasonForNotHiredID = vwoa.ReasonForNotHiredID        
        
   LEFT JOIN(        
    SELECT OfferAcceptedID,ISNULL(ModifiedDate, CreatedDate) AS ModifiedDate, OnBoardingStatusID,        
  ROW_NUMBER() OVER(PARTITION BY OfferAcceptedID ORDER BY ISNULL(ModifiedDate, CreatedDate) DESC)destrank        
  FROM OnBoardingStatusTxn WITH(NOLOCK)        
    )OBSTxn ON OBSTxn.OfferAcceptedID = vwoa.OfferAcceptedID AND OBSTxn.destrank = 1        
   --query for subtract onhold days        
   LEFT JOIN        
   (           
    SELECT OnHoldTotalDay=ISNULL(SUM(OnHoldDays.OnHoldDayCnt),0)        
     ,OnHoldDays.OfferAcceptedID        
    FROM ( SELECT         
      OfferAcceptedID        
      ,CreatedDate=CONVERT(VARCHAR, CreatedDate, 110)         
      ,ModifiedDate=CONVERT(VARCHAR, ModifiedDate, 110)        
      ,OnHoldDayCnt=((DATEDIFF(dd, CONVERT(VARCHAR, CreatedDate, 110), CONVERT(VARCHAR, ModifiedDate, 110)) + 1)        
         -(DATEDIFF(wk, CONVERT(VARCHAR, CreatedDate, 110), CONVERT(VARCHAR, ModifiedDate, 110)) * 2)        
         -(CASE WHEN DATENAME(dw, CONVERT(VARCHAR, CreatedDate, 110)) = 'Sunday' THEN 1 ELSE 0 END)        
         -(CASE WHEN DATENAME(dw, CONVERT(VARCHAR, ModifiedDate, 110)) = 'Saturday' THEN 1 ELSE 0 END))        
     FROM OnBoardingStatusTxn aa        
     WHERE aa.OnBoardingStatusID=4        
     GROUP BY OfferAcceptedID        
      ,CONVERT(VARCHAR, CreatedDate, 110)        
      ,CONVERT(VARCHAR, ModifiedDate, 110)        
     ) OnHoldDays         
    GROUP BY OnHoldDays.OfferAcceptedID        
   )OnHold ON OnHold.OfferAcceptedID = vwoa.OfferAcceptedID        
        
   --end of onhold days subtract from dayto clear        
        
   LEFT JOIN  OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON  OBET.OfferAcceptedID = vwoa.OfferAcceptedID        
   LEFT JOIN  UserMaster OBETUM WITH(NOLOCK) ON  OBET.UserID = OBETUM.UserID        
   LEFT JOIN  OnBoardingStatusMaster OBETST WITH(NOLOCK) ON  OBETST.OnBoardingStatusID = OBSTxn.OnBoardingStatusID        
   LEFT JOIN JobTypeMaster JT WITH(NOLOCK) ON vwoa.JobTypeID = JT.JobTypeID        
    LEFT OUTER JOIN OnboardProcessToAdpTxn ADPO WITH(NOLOCK) ON ADPO.OfferAcceptedID=vwoa.OfferAcceptedID     
      
    
   WHERE      
   (      
 @HiringStatusID = 1 AND @IsOnBoardingBit = 1 and vwoa.HiringStatusID = 1      
    AND ( vwoa.CreatedDate BETWEEN @startdate and @enddate)    --CABID:10555      
   )    --AND CAR.StatusID not in (5,7,8,10,12,13,14,15)    
      ORDER BY vwoa.SelectionID DESC Offset @firstRecord rows      
  FETCH NEXT @pageSize rows ONLY      
  OPTION (RECOMPILE);        
  END      
  DROP TABLE #TempClientAccountRequirmentForInPrg        
        
  SET NOCOUNT OFF        
 END TRY        
        
 BEGIN CATCH        
  EXEC uspErrorHandling        
 END CATCH;        
END

GO

