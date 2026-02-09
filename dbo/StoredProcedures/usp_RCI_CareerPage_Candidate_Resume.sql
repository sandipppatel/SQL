CREATE PROCEDURE [usp_RCI_CareerPage_Candidate_Resume] 
/*
Author		:	Nikita
Created ON.	:	01/12/2015
Description :	Candidate Resume for individual candidate by email and password
Parameter	:	exec [usp_RCI_CareerPage_Candidate_Resume] N'nikitashah@rangam.com',N'zgE4XUmQ32k='
   
*/
  @Email NVARCHAR(255) = null
, @Password NVARCHAR(100)=null
AS 

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	Select (
		Select (
				Select  cand.CandidateID
					   ,cand.FirstName
					   ,cand.LastName
					   ,cand.MiddleName
					   ,cand.Prefix
					   --,cand.SSN
					   ,cand.Email
					   ,cand.Relocation 
					   ,cand.Home 
					   ,cand.Mobile 
					   ,cand.Work 
					   ,cand.WorkExt as 'Extension'
					   ,cand.Fax 
					   ,IsHired=case when Hired.CandidateID>0 then 1 else 0 end
					   ,CONVERT(varchar,NULLIF(cand.Birthdate,'') ,101)  as 'Birthdate' 
					   ,CONVERT(varchar,NULLIF(cand.ProfileUpdatedOn,'') ,101)  as 'ProfileUpdated' 	   	   
					   ,isnull((select top 1 cms.MarriageStatusTypeID
											,cms.CandidateMarriageStatusID  
							from CandidateMarriageStatus cms with (nolock)
								where cms.CandidateID=cand.CandidateID	
								for xml PATH(''), type		
						 ) ,'')
					   ,isnull((select top 1  cp.PortalNameID
									 ,PNM.PortalNameText
					   				  ,cp.PortalResumeID
					   				  ,cp.PortalID
					   	from CandidatePortal cp with (nolock)
						inner join PortalNameMaster PNM with (nolock)
							on Pnm.PortalNameID=CP.PortalNameID
					   		where cp.CandidateID=cand.CandidateID	
					   		for xml PATH(''), type
					   ),'') 
					   ,isnull((select cf.CandidateFlagID
									   ,cf.FlagID
									   ,cf.Comment
					  	from CandidateFlag cf with (nolock)
					  		where cf.CandidateID=cand.CandidateID	
					  		for xml PATH('CandidateFlagMetadata'), type
					   ),'') as 'CandidateFlags'
						
						,isnull((select top 1 dcr.DisplayCandidateResumeID 	
											,dcr.HTMLResumeContent 
									from DisplayCandidateResume dcr with (nolock)
								where dcr.CandidateID=cand.CandidateID	
						 for xml PATH(''), type	
						 ) ,'') 		   			  
						,isnull((select top 1  CONVERT(varchar,NULLIF(cr.CreatedDate,'') ,101)  as 'CreatedDate' 
											 ,cr.ResumeLabel
											 ,cr.ResumeID 
							from CandidateResume cr with (nolock)
								where cr.CandidateID=cand.CandidateID	
						for xml PATH(''), type
						),'') 
				 for xml PATH(''), type	
				)as 'CandidateResume'		  
				,(Select isnull((select top 1 isnull((select top 1 ed.TotalYears 
			   			 							,ed.USExperience
			   			 							,ed.Notes
						 							,ed.ExperienceDetailID
						 							,re.ExperiencesID
													,ejt.ExperienceJobTitleID
						 							,ejt.JobTitleID
						 							,jm.JobTitleText													
						 				from ResumeExperiences re  with (nolock)
						 					left outer join ExperienceDetail ed  with (nolock)
						 							on ed.ExperiencesID=re.ExperiencesID
						 					left outer join ExperienceJobTitle ejt  with (nolock)
						 							on ejt.ExperienceDetailID=ed.ExperienceDetailID
						 					left outer join JobTitleMaster jm  with (nolock)
						 							on jm.JobTitleID=ejt.JobTitleID
			  			 					where  re.ResumeID=cr.ResumeID
			  			 			  for xml PATH(''), type
						 			  ),'') --as 'ResumeExperience'
						 			   ,isnull((select top 1 redu.CandidateEducationID
						 									 ,redu.DegreeName as 'DegreeName'
						 									 ,redu.InstitutionName
						 									 ,redu.PassingYear
						 									 ,redu.EducationDetails
						 						from ResumeEducation redu  with (nolock)
			  			 					where redu.ResumeID=cr.ResumeID
			  			 			  for xml PATH(''), type
						 			  ),'') as 'ResumeEducation'
									,cr.ResumeID as 'ResumeID'
						 			 ,isnull((select isnull((select sd.*
						 										,isnull((select slm.*
						 												 from SkillLevelMaster slm with (nolock)
						 													where slm.SkillLevelID=sd.SkillLevelID	
						 					    					for xml PATH(''), type
						 										) ,'') as 'SkillLevelMaster'
						 
						 										,isnull((select sm.*
						 												 from SkillMaster sm with (nolock)
						 													where sm.SkillID=sd.SkillID
						 					    					for xml PATH(''), type
						 										) ,'') as 'SkillMaster'
						 
						 									 from SkillDetail sd with (nolock)
						 										where sd.SkillsID=rs.SkillsID	
						 					    		for xml PATH('SkillDetailMetadata'), type
						 							) ,'')
						 
						 			  
						 				from ResumeSkills rs with (nolock)
						 					where rs.ResumeID=cr.ResumeID	
			  			 			  for xml PATH(''), type
						 			  ),'')  as 'ResumeSkills'
								 from CandidateResume cr with (nolock)
									where cr.CandidateID=cand.CandidateID	
				           for xml PATH(''), type
						),'')
						,isnull((select top 1  am.AddressID
												,ISNULL(am.Address1,'') as 'Address1'
												,ISNULL(am.Address2,'') as 'Address2'
												,zm.ZIPCodeID as 'ZIPCodeID'
												,ISNULL(zm.ZIPCode,'') as 'ZIPCode'
												,ISNULL(cm.CityName +',','') +isnull(sm.StateShortName+',','')+isnull(zm.ZIPCode,'') as 'DisplayDetailAddress'
								 from CandidateContactTxn cct with (nolock)
									inner join AddressMaster am with (nolock) on am.AddressID=cct.AddressID
									inner join ZIPCodeMaster zm with (nolock) on zm.ZIPCodeID=am.ZIPCodeID
									inner join CityMaster cm with (nolock) on cm.CityID=zm.CityID
									inner join StateMaster sm with (nolock) on sm.StateID=cm.StateID
								where cct.CandidateID=cand.CandidateID	
							for xml PATH(''), type
						   ),'')
						,isnull((select top 1 cjsp.JobSearchPriorityID as 'JobSearchPriorityID'
										,cjsp.CandidateJobSearchPriorityID as 'CandidateJobSearchPriorityID'
								from CandidateJobSearchPriority cjsp with (nolock)
									where cjsp.CandidateID=cand.CandidateID	
							for xml PATH(''), type		
						) ,'') 			
						,isnull((select top 1 cs.IsNegotiable
										   ,cs.MaxSalary
										   ,cs.MinSalary
										   ,cs.PayRateTypeID
										   ,cs.SalaryID
								from CandidateSalary cs with (nolock)
									where cs.CandidateID=cand.CandidateID	
							for xml PATH(''), type		
						) ,'') as 'CandidateSalary'
						,isnull((select top 1 cv.CandidateVisaID
											  ,CONVERT(varchar,NULLIF(cv.VisaExpiryDate,'') ,101) as 'VisaExpiryDate'
											  ,cv.VisaID
								from CandidateVisa cv with (nolock)
									where cv.CandidateID=cand.CandidateID	
							for xml PATH(''), type		
						) ,'') as 'CandidateVisa'
						,isnull((select cjt.CandidateJobtypeTxnID
											  ,cjt.JobTypeID
								from CandidateJobtypeTxn cjt with (nolock)
									where cjt.CandidateID=cand.CandidateID	
							for xml PATH('CandidateJobtypeTxnMetadata'), type		
						) ,'') as 'CandidateJobtypes'
						,isnull((select top 1 cr.SkillLevelID
											,cr.CandidateRatingID
							from CandidateRating cr with (nolock)
								where cr.CandidateID=cand.CandidateID and SkillTypeID=1
							for xml PATH(''), type		
						) ,'') as 'CommunicationSkill'
				 for xml PATH(''), type)
				as 'CandidateDetail'
				,(Select isnull((select top 1 cav.AvailabilityID
									,cav.AvailableWithIn
									,cav.Comment
									,CONVERT(varchar,NULLIF(cav.AvailablityDate,'') ,101) as 'AvailablityDate'
								from CandidateAvailability cav with (nolock)
									where cav.CandidateID=cand.CandidateID 
						for xml PATH(''), type		
					) ,'') as 'CandidateAvailability'
					,cand.Relocation as 'Relocation'
					,isnull((select top 1 cta.CandidateTravelID
									,cta.TravelID
							from CandidateTravel cta with (nolock)
								where cta.CandidateID=cand.CandidateID 
						for xml PATH(''), type		
					) ,'') as 'CandidateTravel'
					,isnull((select  crec.RelocationID
								 ,crec.StateID
								 ,sm.StateName
								 ,crec.CityID
								 ,cm.CityName+ISNULL('('+csm.StateShortName+')','') as 'CityName'
							from CandidateRelocation crec with (nolock)
							left outer join StateMaster sm with (nolock) on sm.StateID=crec.StateID
							left outer join CityMaster cm with (nolock) on cm.CityID=crec.CityID
							left outer join StateMaster csm with (nolock) on csm.StateID=cm.StateID
								where crec.CandidateID=cand.CandidateID 
						for xml PATH('CandidateRelocationInfo'), type		
					) ,'') as 'CandidateRelocations'
					,isnull((select  cref.*
								,isnull((select rtm.*
								 		 from RefTypeMaster rtm with (nolock)
								 			where rtm.RefTypeID=cref.RefTypeID
								 				for xml PATH(''), type
										 ) ,'') as 'RefTypeMaster' 
							 from CandidateReference cref with (nolock)
								where cref.CandidateID=cand.CandidateID 
					 for xml PATH('CandidateReferenceMetadata'), type		
					) ,'') as 'CandidateReferences'
					,isnull((select  cpe.*
							from CandidatePastEmployment cpe with (nolock)
								where cpe.CandidateID=cand.CandidateID 
					 for xml PATH('CandidatePastEmploymentMetadata'), type		
					) ,'') as 'CandidatePastEmployments'
					,isnull((select  ctr.*
							from CandidateTestResult ctr with (nolock)
								where ctr.CandidateID=cand.CandidateID 
					 for xml PATH('CandidateTestResultMetadata'), type		
					) ,'') as 'CandidateTestResults'				
				 for xml PATH(''), type
				)as 'AdditionalInfo'	
				--,(Select isnull((select top 1 cnr.Comment
				--			from CandidateNotRehireable cnr with (nolock)
				--				where cnr.CandidateID = cand.CandidateID  		
				--		 ) ,'') as 'Comment'
				--		 ,isnull(
				--				STUFF((SELECT ', ' + clm.ClientName 
				--				     FROM CandidateNotRehireable cnr with (nolock)
				--					 left outer join CandidateNotRehireableTxn  cnrt with (nolock) on cnrt.CandidateNotRehireableID=cnr.CandidateNotRehireableID
				--					  left outer join Clientmaster  clm with (nolock) on clm.ClientID=cnrt.ClientID
				--				     WHERE cnr.CandidateID = cand.CandidateID 
				--				     FOR XML PATH(''), TYPE)
				--				    .value('.','NVARCHAR(MAX)'),1,2,' '),'') NotRehireableClient
				-- for xml PATH(''), type
				--)as 'CurrentEmploymentInfo'	
				
		   from CandidateMaster cand with (nolock)
		   LEFT JOIN vw_HiredCandidateList hired ON hired.CandidateID = cand.CandidateID	 
			where cand.Email=@Email and cand.Password=@Password
	 for xml PATH(''), type
	 )
	 
	 for xml path('CandidateResumeInformation')
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

