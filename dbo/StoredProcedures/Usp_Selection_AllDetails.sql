

CREATE PROCEDURE [Usp_Selection_AllDetails] 
/*
Author		: Nikita
Created On	: 1/01/2016
Description	: Selection all details...............
				Task 1467
				--Updated By Shailesh Desai ON 19/09/2016 For Submission Pay Rate
Updated By: Haresh Kyada
		Date : 07/06/2017
		Desc : Candidate portal check for call log	
Parameters	: 
			EXEC  [dbo].[Usp_Selection_AllDetails] 7039880
			EXEC  [dbo].[Usp_Selection_AllDetails] 0, 1,25
			EXEC  [dbo].[Usp_Selection_AllDetails] 0, 1,64645--no data
					
*/
	@SelectionID INT = 0,
	@RequirementID int =0, 
	@CandidateID INT  =0 

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON


		
	Select   s.SelectionID 
			,s.SelectionDate
			,ss.SingleSelectionID
			,ss.ActionID 
		   ,cm.CandidateID
		    ,cm.FirstName
			,cm.LastName
		   ,nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'') AS CandidateName
		   ,nullif(FirstName,' ') AS SMSCandidateName
		   ,cm.Email as 'CandidateEmail'	
		   ,cm.Birthdate as 'CandidateBirthdate'
		   ,CandidatePhone=COALESCE(cm.Mobile,cm.home,cm.work,cm.OtherPhoneNumber)
		   ,rm.RequirementID
		   ,IsPipelineRequirement=case when EXISTS(Select 1 from RequirementPipelineTxn  WITH(NOLOCK)
															WHERE PipeLinedRequirementID=rm.RequirementID)
							then 1 else 0 end ---Task 1467
		   ,rm.RequirementCode
		   ,rm.ClientJobCode 
		   ,rm.RequirementJobDescription
		   ,rm.RequirementOpenDate
		   ,rm.RequirementDuration 
		  ,RequirementContractType=
			CASE WHEN SS.ActionID =2 THEN  ----WHEN GENERATE EMAIL ON PROSPECTIVE LEVEL DEISPLAY CONTRACT TYPE FROM PRSPECTIVE
				(SELECT ctm.ContractTypeText 
				 FROM ContractTypeMaster CTM with(nolock)
					INNER JOIN  MultipleSelection ms with(nolock) on ms.SelectionID=SS.SelectionID
					INNER JOIN   ProspectiveTXN pTxn with(nolock) on pTxn.MultipleSelectionID=ms.MultipleSelectionID
					INNER JOIN   ProspectiveMaster PM with(nolock) on PM.ProspectiveID=pTxn.ProspectiveID
					WHERE CTM.ContractTypeID=PM.ContractTypeID) 
			ELSE
			 STUFF((SELECT ', ' +  ctm.ContractTypeText
				 FROM RequirementContractTypeTxn rct
		  		 inner join ContractTypeMaster ctm on ctm.ContractTypeID=rct.ContractTypeID
				 WHERE rct.RequirementID = rm.RequirementID
				 FOR XML PATH(''), TYPE)
				.value('.','NVARCHAR(MAX)'),1,2,' ') --as 'RequirementContractType'
			END
		   ,RequirementLocation=concat(nullif(ram.Address1,''),+ ',' + ram.Address2)
		   ,COALESCE(rCT.CityName + ',','')+ COALESCE(rSM.StateShortName + ',','')+ rzcm.ZIPCode as 'RequirementAddress'
		   ,nullif(rCT.CityName,'') AS ReqCityName
		   ,rst.RequirementHoursPerWeek
		   ,rst.RequirementShiftTimingFrom + ' - '+rst.RequirementShiftTimingTo as 'RequirementShiftTime'
		   ,jtm.JobTypeText as 'RequirementJobType'
		   ,jtlm.JobTitleText as 'RequirementJobTitle'
		   ,clm.ClientID
		   ,clm.ClientName
		   ,(Select ms.MultipleSelectionID
					from MultipleSelection ms with(nolock) where  ms.SelectionID=s.SelectionID and ActionTaken=3--'submission stage'
			) as 'SubmissionMultipleSelectionID'
		   ,(Select top 1 cra.ClientCRAEmail
					from ClientCRA cra with(nolock) 
					where  cra.ClientID=clm.ClientID) as 'ClientCRAEmail'
		   ,COALESCE(clam.Address1 + ',','')+ COALESCE(clCT.CityName + ',','')+ COALESCE(clSM.StateShortName + ',','')+ clzcm.ZIPCode as ClientAddress		  
		   ,rc.ResourceCoordinatorEmail
		   ,rc.RCDisplayUserName
		   ,(Select top 1 rmngrfm.Email
					from UserMaster rmngr with(nolock) 
						left outer join FromEmailMaster rmngrfm with(nolock) on rmngrfm.UserID=rmngr.UserID						
					where rmngrfm.IsActive=1 and  rmngr.UserID=rut.RequirementManager and rmngrfm.ClientAccountTypeID=clm.ClientAccountTypeID ) as 'RequirementManagerEmail'
		   ,(Select top 1 rtlfm.Email
					from UserMaster rtl with(nolock)
						left outer join FromEmailMaster rtlfm with(nolock) on rtl.UserID=rtlfm.UserID 
					where rtlfm.IsActive=1 and   rtl.UserID=rut.TeamLead and rtlfm.ClientAccountTypeID=clm.ClientAccountTypeID) as 'TeamLeadEmail'
		   ,AMS.AccountManagerEmail
		   ,AMs.AMDisplayUserName
		   ,AMs.AMExtension
		   ,clm.IsSubmissionConfirmationRequired
		   ,SCD.SubmissionConfirmedDetailID
		   ,rd.CreatedDate AS RDCreatedDate	
		   ,sm.PayRateToCandidate As PayRateToCandidate  
		   ,sm.PayRateTypeID As PayRateTypeID 
		   ,sm.IsRTS
		   ,PortalNameID=(select PortalNameID From CandidatePortal CP with(Nolock) where cp.CandidateID=S.CandidateID and CP.PortalNameID=18)
	from Selection s with(nolock)
		left outer join SingleSelection ss with(nolock) on ss.SelectionID=s.SelectionID
		inner join CandidateMaster cm with(nolock) on cm.CandidateID=s.CandidateID
		inner join RequirementMaster rm with(nolock) on rm.RequirementID=s.RequirementID

		
		left outer join RequirementLocation rl with(nolock) on rl.RequirementID=rm.RequirementID
		left outer join AddressMaster ram with(nolock) on ram.AddressID=rl.AddressID
		left outer join ZIPCodeMaster rzcm with(nolock) on ram.ZIPCodeID=rzcm.ZIPCodeID
		left outer join CityMASter rCT WITH (NOLOCK) ON rCT.CityID = rZCM.CityID
		left outer join StateMASter rSM WITH (NOLOCK) ON rSM.StateID = rCT.StateID	

		left outer join ClientMaster clm with(nolock) on rm.ClientID=clm.ClientID
		left outer join ClientAddressTxn catxn with(nolock) on catxn.ClientID=clm.ClientID
		left outer join AddressMaster clam with(nolock) on clam.AddressID=catxn.AddressID
		left outer join ZIPCodeMaster clzcm with(nolock) on clam.ZIPCodeID=clzcm.ZIPCodeID
		left outer join CityMASter clCT WITH (NOLOCK) ON clCT.CityID = clZCM.CityID
		left outer join StateMASter clSM WITH (NOLOCK) ON clSM.StateID = clCT.StateID	

		left outer join RequirementShiftTimings rst with(nolock) on rm.RequirementID=rst.RequirementID

		left outer join JobTypeMaster jtm with(nolock) on rm.JobTypeID=jtm.JobTypeID

		left outer join JobTitleMaster jtlm with(nolock) on jtlm.JobTitleID=rm.JobTitleID
		
		left outer join RequirementDates rd with(nolock) on rd.RequirementID=rm.RequirementID

		left outer join RequirementUserTxn rut with(nolock) on rm.RequirementID=rut.RequirementID
		Left outer join SubmissionConfirmedDetail SCD WITH(NOLOCK) ON SCD.SelectionID = s.SelectionID 
		Left outer join MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = s.SelectionID and MS.ActionTaken=3
		Left outer join SubmissionTXN STX WITH(NOLOCK) ON STX.MultipleSelectionID = MS.MultipleSelectionID
		Left outer join SubmissionMaster SM WITH(NOLOCK) ON SM.SubmissionID = STX.SubmissionID
		Left outer join (
		 Select AM.UserID,rcuctxn.ClientAccountTypeID
						, rcfm.Email as 'AccountManagerEmail'
						,AM.DisplayUserName as 'AMDisplayUserName'
						,AM.Extension as 'AMExtension'
					from UserMaster AM with(nolock) 
						left outer join UserCompanyTxn rcuctxn with(nolock) on rcuctxn.UserID=AM.UserID 	
						left outer join FromEmailMaster rcfm with(nolock) on rcfm.FromEmailID=rcuctxn.FromEmailID						
					where  AM.IsActive=1 ) as AMS
					on AMs.UserID=rut.AccountManager and AMS.ClientAccountTypeID=clm.ClientAccountTypeID -- Added by Nehal
		


		left join (Select RCUM.UserID,rcuctxn.ClientAccountTypeID
						, rcfm.Email as 'ResourceCoordinatorEmail'
						,RCUM.DisplayUserName as 'RCDisplayUserName'
					from UserMaster RCUM with(nolock) 
						left outer join UserCompanyTxn rcuctxn with(nolock) on rcuctxn.UserID=RCUM.UserID 	
						left outer join FromEmailMaster rcfm with(nolock) on rcfm.FromEmailID=rcuctxn.FromEmailID						
					where  RCUM.IsActive=1 ) as rc
					on rc.UserID=rut.ResourceCoordinator and rc.ClientAccountTypeID=clm.ClientAccountTypeID
		
			
			where
			(
				((@SelectionID<>0 and @SelectionID is not null) and 	s.SelectionID=@SelectionID)
		  or(s.CandidateID=@CandidateID and s.RequirementID=@RequirementID)
					
			)


		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

