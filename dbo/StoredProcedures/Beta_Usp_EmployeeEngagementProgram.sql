  
CREATE PROCEDURE [dbo].[Beta_Usp_EmployeeEngagementProgram]        
/*        
 Author  : Shailesh Desai        
 Created date: 02-JAN-2019        
 Description : Get Employee Hired List For Rangam Cares.....        
  Parameters : Exec [Beta_Usp_EmployeeEngagementProgram] 0,0,1        
       @UserId = 0        
        
    --Updated By : Sweta Rana--5/8/2020        
    -- Added JobTypeID to select        
SrNo.      UpdatedDate       UpdatedBy        Description            
  1.       Oct 30 2024       Drashti patel    to include status Offboarding Initiated in the list for CAB 10902        
  2.    Nov 12 2024  Shailesh Desai  CAB ID 10870 - Add Call count condition for Redeployment updates call count   
  3.  Mar 26 2025    Srishti Gaur  making currency symbol dynamic CABID:10809  
*/        
 --Declare        
  @Type   int = 0    -- 0 for Hired employee , 1 for Upcoming Ends(Project Ends in One Months).        
  ,@UserID   INT = 0        
 ,@CompanyID  TINYINT = 0     
 ,@isRedeploymentCallAccess BIT = 0        
AS               
BEGIN                  
 BEGIN TRY        
 SET NOCOUNT ON;         
 --declare @cnt int = 0, @firstRecord int         
 --SET @firstRecord = (@pageNo - 1) * @pageSize         
         
  Declare @RedeploymentCallTemplateID INT        
    SELECT @RedeploymentCallTemplateID = KEYValue FROM AppConfig  WITH (NOLOCK) WHERE KeyText='CallConversation.RedeploymentCalls.TemplateID' AND CompanyID=@CompanyID        
    
  SELECT         
       top 10 ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),ISNULL(CM.Email,'cm'))AS CandidateName,            
         CM.CandidateID,        
         CM.FirstName,        
         CM.LastName,        
         Birthdate = FORMAT(CM.Birthdate,'MM/dd'),        
         EmailTo=CM.Email,        
         CLM.ClientID,        
         CLM.ClientName,        
         CTM.CityName AS CandidateCity,        
         STM.StateName AS CandidateState,        
         RCTM.CityName AS RequirementCity,        
         RSTM.StateName AS RequirementState,        
         OfferAcceptedStartDate=convert(varchar(12),OAM.OfferAcceptedStartDate,101),        
         OfferAcceptedEndDate = convert(varchar(12),ISNULL(EE.EmploymentExpectedEndDate,OAM.OfferAcceptedEndDate),101),        
         RM.RequirementID,        
         RM.RequirementCode,        
         JTM.JobTitleText,        
         CCT.ClientContactName,        
         EOATXN.EmploymentOATXNID,        
         S.SelectionID,        
         OAM.OfferAcceptedID,        
         CAT.ClientAccountName,        
         OAM.ContractTypeID,        
         --ContractTypeText = CASE WHEN OAM.ContractTypeID = 1 THEN 'Employment-Agreement' ELSE CTMx.ContractTypeText END,        
         --CTMx.ContractTypeText,        
         OAM.BillRateFromClient,        
         OAM.PayRateToCandidate,        
         DATEDIFF(day,GETDATE(),ISNULL(ISNULL(EE.EmploymentExpectedEndDate,OAM.OfferAcceptedEndDate),GETDATE())) AS EndDateDiff,        
         Count(1)Over() as TotalCount,        
         EPSM.EmploymentProjectStatusText,        
         FurloughCount = (Select Count(1) From EmployeeFurlough EF WITH (NOLOCK) Where EF.EmploymentOATXNID = EOATXN.EmploymentOATXNID),        
         VerificationCount = (Select Count(1) From EmploymentVerification EV WITH (NOLOCK) Where EV.EmploymentOATXNID = EOATXN.EmploymentOATXNID),        
         CounselingCount = (Select Count(1) From EmploymentCounselling WITH (NOLOCK) Where EmploymentOATXNID = EOATXN.EmploymentOATXNID),        
         TrainingCount = (Select Count(1) From EmploymentTraining WITH (NOLOCK) Where EmploymentOATXNID = EOATXN.EmploymentOATXNID),        
         TerminateCount = (Select Count(1) From ContractorTerminationRequest WITH (NOLOCK) Where EmploymentOATXNID = EOATXN.EmploymentOATXNID),        
         SponsorshipCount = (Select Count(1) From EmploymentSponsorship WITH (NOLOCK) Where EmploymentOATXNID = EOATXN.EmploymentOATXNID),        
         ShiftCount = (Select Count(1) From EmploymentShiftChange WITH (NOLOCK) Where EmploymentOATXNID = EOATXN.EmploymentOATXNID),        
         Delayed = (Select Count(1) From EmployeeDelayed WITH (NOLOCK) Where EmploymentOATXNID = EOATXN.EmploymentOATXNID),        
         TimeOff = (Select Count(1) From EmployeeTimeOff WITH (NOLOCK) Where EmploymentOATXNID = EOATXN.EmploymentOATXNID),        
         DelayeDone = ISNULL((Select top 1 1 From EmployeeDelayed WITH (NOLOCK) Where EmploymentOATXNID = EOATXN.EmploymentOATXNID AND CAST(CreatedDate AS DATE) = CAST(GETDATE() AS DATE) ORDER BY CreatedDate DESC),0),        
         TimeOffDone = ISNULL((Select top 1 1 From EmployeeTimeOff WITH (NOLOCK) Where EmploymentOATXNID = EOATXN.EmploymentOATXNID AND CAST(CreatedDate AS DATE) = CAST(GETDATE() AS DATE) ORDER BY CreatedDate DESC),0),        
         SMSCount = (Select Count(1) From SMSMaster SM WITH (NOLOCK)        
            INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = SM.UserID        
        Where UM.RoleID = 23 AND SM.CandidateID = S.CandidateID),        
         CallCount =  (SELECT SUM(CountValue) FROM (    
   Select Count(1) AS CountValue From CandidateCallConversationTxn SM WITH (NOLOCK)        
            INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = SM.UserID        
        Where UM.RoleID = 23 AND SM.CandidateID = S.CandidateID    
  UNION ALL    
  Select Count(1) AS CountValue From CandidateCallConversationTxn SM WITH (NOLOCK)     
  Inner Join CallConversation CC WITH (NOLOCK) ON cc.CallConversationID = SM.CallConversationID    
            INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = SM.UserID        
        Where (@isRedeploymentCallAccess = 1 AND CC.TemplateID = @RedeploymentCallTemplateID)    
  AND SM.CandidateID = S.CandidateID    
  ) AS CombinedCounts),        
       EmailCount = (SELECT COUNT(1) FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)        
           INNER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID           
           WHERE rvcCan.CandidateID = S.CandidateID AND rvc.EmailTo LIKE '%rangamcares@rangam.com%')                     
       ,ISNULL(ED.WorkEmail,'--') AS WorkEmail        
       ,ISNULL(ED.WorkPhone,'--') AS WorkPhone         
       ,IsWorkingRemote =ISNULL((SELECT TOP 1 IsRemote from EmploymentRemoteDetails WITH(NOLOCK) where EmploymentOATXNID=EOATXN.EmploymentOATXNID AND CAST(RemoteEndDate AS DATE) >= CAST(GETDATE() AS DATE) Order by CreatedOrModifiedDate DESC),0)         
       ,amuser.DisplayUserName as AccountManager        
       ,RM.JobTypeID as JobTypeID   
    ,CMS.CurrencySymbol as CurrencySymbol  
       FROM Selection S WITH (NOLOCK)        
       INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID        
       INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID        
       INNER JOIN CandidateMaster AS CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID        
       INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID        
       INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID        
       left outer join RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID        
       left outer join ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID        
       LEFT JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID        
       Left JOIN ClientHolding CH WITH (NOLOCK) ON CH.ClientID = RM.ClientID        
       LEFT JOIN ClientAccountType CAT WITH (NOLOCK) ON CAT.ClientAccountTypeID = CLM.ClientAccountTypeID        
       LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID        
       LEFT OUTER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID               
       --INNER JOIN ContractTypeMaster CTMx WITH(NOLOCK) ON CTMx.ContractTypeID = OAM.ContractTypeID        
       LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID        
       LEFT OUTER JOIN EmploymentMaster EM WITH (NOLOCK) ON EM.EmploymentMasterID = EOATXN.EmploymentMasterID        
       LEFT OUTER JOIN EmploymentDetail ED WITH (NOLOCK) ON ED.EmploymentOATXNID = EOATXN.EmploymentOATXNID        
       LEFT OUTER JOIN Employment AS E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID        
       LEFT OUTER JOIN        
      ( SELECT EmploymentOATXNID,        
         EmploymentExpectedEndDate,        
         ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID        
            ORDER BY ModifiedDate DESC)destrank        
       FROM EmploymentEnd) EE ON EE.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND destrank=1        
       LEFT OUTER JOIN EmploymentProjectStatusDetail EPST WITH (NOLOCK) ON EPST.EmploymentOATXNID = EOATXN.EmploymentOATXNID              
       LEFT OUTER JOIN EmploymentProjectStatusMaster AS EPSM  WITH (NOLOCK) ON EPST.EmploymentProjectStatusMasterID=EPSM.EmploymentProjectStatusMasterID --       Left outer join dbo.EmploymentEnd as EE on EE.EmploymentOATXNID =  EOATXN.OfferAcceptedTXNID 
  
       Left OUTER JOIN CandidateContactTxn CTX WITH (NOLOCK) ON CTX.CandidateID = CM.CandidateID        
       Left OUTER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CTX.AddressID        
       Left OUTER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID        
       Left OUTER JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID        
       Left OUTER JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID        
       Left Join RequirementLocation RL WITH(NOLOCK) ON RL.RequirementID = RM.RequirementID        
       Left OUTER JOIN AddressMaster RAM WITH (NOLOCK) ON RAM.AddressID = RL.AddressID        
       Left OUTER JOIN ZIPCodeMaster RZM WITH (NOLOCK) ON RZM.ZIPCodeID = RAM.ZIPCodeID        
       Left OUTER JOIN CityMaster RCTM WITH (NOLOCK) ON RCTM.CityID = RZM.CityID        
       Left OUTER JOIN StateMaster RSTM WITH (NOLOCK) ON RSTM.StateID = RCTM.StateID        
       Left OUTER JOIN RequirementUserTxn rut WITH (NOLOCK) ON rut.RequirementID = RM.RequirementID        
       Left OUTER JOIN usermaster amuser WITH (NOLOCK) ON amuser.UserID = rut.AccountManager       
	   LEFT OUTER JOIN CurrencyMaster CMS WITH (NOLOCK) ON CMS.CountryID = RM.CountryID  
       --LEFT OUTER JOIN EmploymentRemoteDetails ERD WITH (NOLOCK) ON ERD.EmploymentOATXNID=EOATXN.EmploymentOATXNID        
       WHERE RM.ClientID <> 110         
      AND EPSM.EmploymentProjectStatusMasterID IN(1,10,11,17)  --in (4,5,7,8) --CAB ID : 10902        
      AND OAM.HiringStatusID = 2        
      AND MS.ActionTaken=7        
      AND SS.ActionID = 7        
      AND CLM.ClientAccountTypeID = 1        
      AND ((@UserId <> 0 AND CH.RangamCareID = @UserId) OR (@UserId = 0 AND 1 = 1))        
      AND ((@Type <> 0 AND (DATEDIFF(DAY,GETDATE(),ISNULL(ISNULL(EE.EmploymentExpectedEndDate,OAM.OfferAcceptedEndDate),GETDATE())) > 0        
      AND DATEDIFF(DAY,GETDATE(),ISNULL(ISNULL(EE.EmploymentExpectedEndDate,OAM.OfferAcceptedEndDate),GETDATE())) < 31))        
       OR (@Type = 0 AND 1 = 1))        
      AND S.CompanyID = @CompanyID        
       ORDER BY ISNULL(EE.EmploymentExpectedEndDate,OAM.OfferAcceptedEndDate) ASC        
         
     --Offset @firstRecord rows        
 --FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);        
         
 END TRY               
 BEGIN CATCH        
   EXEC uspErrorHandling         
 END CATCH;        
END

GO

