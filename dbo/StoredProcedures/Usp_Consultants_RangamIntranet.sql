
CREATE PROCEDURE [dbo].[Usp_Consultants_RangamIntranet]
/*
	Author		:	Sandip and Niraj
	Created date:	24-Sept-2014
	Description :	Get Employee details...
 	Parameters	:	Exec [Usp_Consultants_RangamIntranet] 
 						 
*/
  
AS       
BEGIN          
	BEGIN TRY
	SET NOCOUNT ON; 
		
		 
 
						
		SELECT DISTINCT	
					CM.CandidateID as [Candidate_Id],
					E.EmploymentStartDate as [Offer_StartDate]  ,
					ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate)   as [Employment_EndDate],
					RM.RequirementCode as [Req_Code],
					CL.ClientName as [Company_Name],
					Concat( LTRIM(RTRIM(isnull(CM.FirstName, ''))),SPACE(1), RTRIM(Ltrim(isnull(CM.LastName, '')))) [Candidate_Name],
					CM.Email as [EMail1],
					EPSD.ProjectStatusComment as [Hiring_Comment],
					E.EmploymentID as [Employee_Id],
					jtm.JobTitleText AS [Job_title],
					CCT.ClientContactName AS [Contact_Person],
					vca.StateShortName AS [State_ShortName], 
					cat.CategoryName AS [Category],
					ESD.SupervisorName	AS [Supervisor],
					vca.CityName as [homecity],
					vca.StateName as [homestate],
					RLA.Address1 as [jobcity],
					TL.DisplayUserName as [TL] , 
					TL.UserEmail as [TL_Email_Id] ,
			 		AM.DisplayUserName as [AM],
			 		AM.UserEmail as [AM_Email_Id]--,
			 		--'' as [Password],
			 		--HSM.HiringStatusID as [Hiring_Status]	 
					FROM Selection S WITH(NOLOCK)
					inner join SingleSelection SS WITH(NOLOCK)					on S.SelectionID=SS.SelectionID
					inner join CandidateMaster CM WITH(NOLOCK)					on CM.CandidateID=S.CandidateID
					inner join RequirementMaster RM WITH(NOLOCK)					on S.RequirementID=RM.RequirementID
					inner join JobTitleMaster JTM WITH(NOLOCK)						on JTM.JobTitleID=RM.JobTitleID
					inner join ClientMaster CL WITH(NOLOCK)							on RM.ClientID=CL.ClientID
					inner join MultipleSelection MS WITH(NOLOCK)					on MS.SelectionID=S.SelectionID
					inner join OfferAcceptedTXN OAT WITH(NOLOCK)					on OAT.MultipleSelectionID=MS.MultipleSelectionID
					inner join OfferAcceptedMaster OAM WITH(NOLOCK)					on OAM.OfferAcceptedID=OAT.OfferAcceptedID
					LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)	on EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
					INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)					on HSM.HiringStatusID=OAM.HiringStatusID
					LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)		ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
					LEFT OUTER JOIN CandidateContactTxn CCTX WITH(NOLOCK)					on CCTX.CandidateID=CM.CandidateID  
					LEFT OUTER JOIN Employment E WITH(NOLOCK)						on EOTxn.EmploymentOATXNID=E.EmploymentOATXNID
					LEFT OUTER JOIN RequirementVMSManager RVM WITH(NOLOCK)			on RVM.RequirementID = RM.RequirementID
					LEFT OUTER JOIN ClientContactTxn CCT WITH(NOLOCK)				on CCT.ClientContactTxnID = RVM.ClientContactTxnID
					LEFT OUTER JOIN View_Candidate_Address vca WITH(NOLOCK)			on vca.CandidateID=cm.CandidateID
					LEFT OUTER JOIN CategoryMaster CAT WITH(NOLOCK)					on CAT.CategoryID = rm.CategoryID
					LEFT JOIN EmploymentSupervisorDetail ESD WITH(NOLOCK)   		ON ESD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
					LEFT JOIN RequirementLocation RL WITH(NOLOCK)					ON RL.RequirementID = RM.RequirementID
					LEFT JOIN AddressMaster RLA WITH(NOLOCK)						ON RL.AddressID= RLA.AddressID
					LEFT OUTER JOIN RequirementUserTxn RUM WITH(NOLOCK)				ON RUM.RequirementID = RM.RequirementID
					LEFT OUTER JOIN UserMaster AM WITH(NOLOCK)						on AM.UserID = RUM.AccountManager
					LEFT OUTER JOIN UserMaster TL WITH(NOLOCK)						on TL.UserID = RUM.TeamLead
					INNER JOIN EmploymentMaster EM on em.EmploymentMasterID=EOTxn.EmploymentMasterID
					LEFT OUTER JOIN (
							
							SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
								FROM EmploymentEnd  
                    
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1
					where SS.ActionID=7	and MS.ActionTaken=7  
						--and (CL.ClientID <> 110)
						--and (ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate) is null OR CONVERT(DATETIME,ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate) ) >= GETDATE())
						AND HSM. HiringStatusID = 2  
							 and EmploymentProjectStatusMasterID = 1 
		 
				--ORDER BY OAM.CreatedDate DESC, OAM.ModifiedDate DESC
				OPTION (RECOMPILE);
		  
			 
			 
				
		 
		 
		 
		  
	
	--SELECT 		 
	--			 RM.RequirementID
	--			,RM.RequirementCode
	--			,JTM.JobTitleText
	--			,CL.ClientID
	--			,CL.ClientName
	--			,CCT.ClientContactName				
	--			,OfferAcceptedStartDate=convert(varchar(12),OAM.OfferAcceptedStartDate,101)
	--			,OfferAcceptedEndDate = convert(varchar(12),ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate),101) 
	--			,OAM.OfferAcceptedID
	--			,EOTxn.EmploymentOATXNID 
			 
 
	--			,AM.DisplayUserName as AccountManager
	--			,HiringManager=stuff(
	--			  (
	--				 select ',' + s.ClientHiringManagerName 
	--				 from ClientHiringManagerMaster s WITH(NOLOCK)
	--					inner join RequirementHiringManagerTxn  rhTxn WITH(NOLOCK) 
	--				 on rhTxn.ClientHiringManagerID=s.ClientHiringManagerID
	--				 where rhTxn.RequirementID=rm.RequirementID
	--				 FOR XML PATH ('')), 1, 1, '') 
	--			,case when ( DATEADD(day, 90, E.EmploymentStartDate)<=GETDATE()) then 1 else 0 end as IsEligibleHealthInsurance 
				
	--			,ISNULL(convert(varchar(12),E.BillRate) +'/'+PRM.PayRateTypeText,'') as 'BillRateFromClient'
	--			,ISNULL(convert(varchar(12),E.PayRate) +'/'+PRM.PayRateTypeText,'') as 'PayRateToCandidate'
	--			,EmploymentStartDate=convert(varchar(12),E.EmploymentStartDate,101)
	--			,EmploymentExpectedEndDate=convert(varchar(12),enddate.EEDate,101) 
				 
	--			,FlagID=(SELECT FlagID AS EEDate FROM CandidateFlag CF WITH(NOLOCK) 
	--				where cf.FlagID=6 AND cf.CandidateID=cm.CandidateID )
	--			,ESD.SupervisorName
	--			,Count(1)Over() as TotalCount
	--			,DateOfBirth=case when 1900=datepart(year,cm.Birthdate) then CONVERT(varchar(5),cm.Birthdate,101) else  convert(varchar(12),cm.Birthdate,101)  end
				
				
	--			FROM #TempSelectionIDtest C
	--			inner join Selection S WITH(NOLOCK) on c.SelectionID=s.SelectionID				
	--			inner join SingleSelection SS WITH(NOLOCK)	on S.SelectionID=SS.SelectionID
	--			inner join CandidateMaster CM WITH(NOLOCK)	on CM.CandidateID=S.CandidateID
	--			inner join RequirementMaster RM WITH(NOLOCK) on S.RequirementID=RM.RequirementID
	--			inner join JobTitleMaster JTM WITH(NOLOCK)	on JTM.JobTitleID=RM.JobTitleID
	--			inner join ClientMaster CL WITH(NOLOCK)		on RM.ClientID=CL.ClientID
	--			left outer join RequirementVMSManager RVM WITH(NOLOCK)			on RVM.RequirementID = RM.RequirementID
	--			left outer join RequirementUserTxn RUM WITH(NOLOCK)			on RUM .RequirementID = RM.RequirementID
	--			left outer join UserMaster AM WITH(NOLOCK)			on AM.UserID = RUM.AccountManager

	--			left outer join ClientContactTxn CCT WITH(NOLOCK)				on CCT.ClientContactTxnID = RVM.ClientContactTxnID
	--			inner join MultipleSelection MS WITH(NOLOCK)					on MS.SelectionID=S.SelectionID
	--			inner join OfferAcceptedTXN OAT WITH(NOLOCK)					on OAT.MultipleSelectionID=MS.MultipleSelectionID
	--			inner join OfferAcceptedMaster OAM WITH(NOLOCK)					on OAM.OfferAcceptedID=OAT.OfferAcceptedID
	--			left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)					on EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
	--			left outer join Employment E WITH(NOLOCK)					on EOTxn.EmploymentOATXNID=E.EmploymentOATXNID
	--			Left Outer join PayRateTypeMaster PRM WITH(NOLOCK)		on PRM.PayRateTypeID = e.PayRateTypeID
	--			inner join HiringStatusMaster HSM WITH(NOLOCK)					on HSM.HiringStatusID=OAM.HiringStatusID
	--			LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)					ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
	--			LEFT JOIN EmploymentSupervisorDetail ESD WITH(NOLOCK)				
	--					ON ESD .EmploymentOATXNID = EOTxn.EmploymentOATXNID
	--			inner join EmploymentMaster EM on em.EmploymentMasterID=EOTxn.EmploymentMasterID
	--			LEFT OUTER JOIN (
	--						SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate
	--						 FROM EmploymentEnd ED WITH(NOLOCK) 
	--							where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
	--														Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
	--							Group by ED.EmploymentOATXNID 
	--				) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
	--			Left outer join View_Candidate_Address vca WITH(NOLOCK)  on vca.CandidateID=cm.CandidateID
				
	--			left join RequirementLocation rl on rl.RequirementID=s.RequirementID
	--			left join AddressMaster ram on ram.AddressID=rl.AddressID
				 
				 

				 


	--		 where EOTxn.EmploymentOATXNID is not null 
			 
	--		 Order by OAM.CreatedDate DESC, OAM.ModifiedDate DESC
		 
	
	
	

	 
	 
	 SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling 
	END CATCH;
END

GO

