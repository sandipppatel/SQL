
CREATE PROCEDURE [Beta_Usp_Career_Candidate_Resume] 
/*
Author		:	Apeksha Patel
Created ON.	:	18-March-2019
Description :	Candidate Resume for individual candidate
Parameter	:	EXEC [Beta_Usp_Career_Candidate_Resume] 952789
   
*/
 @ID INT = 0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	Select(
	
		Select (
				Select  cand.CandidateID
					   ,cand.FirstName
					   ,cand.LastName
					   ,cand.MiddleName
					   ,cand.Prefix
					   ,cand.SSN
					   ,cand.Email
					   ,isnull(cand.VerifiedByEmail,0) as VerifiedByEmail
					   ,cand.Relocation 
					   ,cand.Home 
					   ,cand.Mobile 
					   ,cand.Work 
					   ,cand.WorkExt as 'Extension'
					   ,cand.Fax 
					   ,cand.OtherPhoneNumber 
					   ,cand.IsRAR
					   ,CN.Notes
					   ,CandidateReferredByID
					   ,ReferredName
						,ReferredEmail
						,ReferredPhone
						,ReferredRelationship
						,CR.ClientID AS ReferredClientID
						,IsRCIEmployee
					   ,CONVERT(varchar,NULLIF(cand.Birthdate,'') ,101)  as 'Birthdate'
					   ,CONVERT(varchar,NULLIF(cand.Birthdate,'') ,101)  as 'HRBirthdate'  
					   ,CONVERT(varchar,NULLIF(cand.ProfileUpdatedOn,'') ,101)  as 'ProfileUpdated' 	   	   
					   ,CONVERT(varchar,NULLIF(cand.CreatedDate,'') ,101)  as 'CandidateCreatedDate'
					   ,isnull((select top 1 cms.MarriageStatusTypeID
											,cms.CandidateMarriageStatusID  
							from CandidateMarriageStatus cms with (nolock)
								where cms.CandidateID=cand.CandidateID	
								for xml PATH(''), type		
						 ) ,'')
					   ,isnull((select top 1  cp.PortalNameID 
									  ,pnm.PortalNameText
					   				  ,cp.PortalResumeID
					   				  ,cp.PortalID
					   	from CandidatePortal cp with (nolock)
							inner join portalNameMaster PNM with (nolock)
								on Pnm.portalNameID=Cp.PortalNameID
					   		where cp.CandidateID=cand.CandidateID	
					   		for xml PATH(''), type
					   ),'')
					   ,IsHired=case when Hired.CandidateID>0 then 1 else 0 end
					   ,VM.VisaName AS VisaStatus			   
					   ,isnull((select top 1  am.AddressID
												,ISNULL(am.Address1,'') as 'Address1'
												,ISNULL(am.Address2,'') as 'Address2'
												,zm.ZIPCodeID as 'ZIPCodeID'
												,ISNULL(zm.ZIPCode,'') as 'ZIPCode'
												,ISNULL(cm.CityName +',','') +isnull(sm.StateShortName +',','')+isnull(CNM.CountryShortName,'') as 'DisplayDetailAddress'
								 from CandidateContactTxn cct with (nolock)
									inner join AddressMaster am with (nolock) on am.AddressID=cct.AddressID
									inner join ZIPCodeMaster zm with (nolock) on zm.ZIPCodeID=am.ZIPCodeID
									inner join CityMaster cm with (nolock) on cm.CityID=zm.CityID
									inner join StateMaster sm with (nolock) on sm.StateID=cm.StateID
									Inner Join CountryMaster CNM with (nolock) on CNM.CountryID = sm.CountryID
								where cct.CandidateID=cand.CandidateID	
							for xml PATH(''), type
						   ),'')
					   ,isnull((select cf.CandidateFlagID
									   ,cf.FlagID
									   ,cf.Comment
					  	from CandidateFlag cf with (nolock)
					  		where cf.CandidateID=cand.CandidateID	
					  		for xml PATH('CandidateFlagMetadata'), type
					   ),'') as 'CandidateFlags'
						,isnull((select  sr.ResumeID
										,sr.FileName
										,sr.CreatedDate										
							from SubmissionResume sr with (nolock)
								where sr.CandidateID=cand.CandidateID 
							 for xml PATH('SubmissionResumeMetadata'), type		
							) ,'') as 'SubmissionResumes'
						--,isnull((select top 1 dcr.DisplayCandidateResumeID 	
						--					,dcr.HTMLResumeContent as HTMLResumeContent
						--			from DisplayCandidateResume dcr with (nolock)
						--		where dcr.CandidateID=cand.CandidateID	
						-- for xml PATH(''), type	
						-- ) ,'') 
						--,isnull((select top 1 cv.CandidateVisaID
						--					  ,CONVERT(varchar,NULLIF(cv.VisaExpiryDate,'') ,101) as 'VisaExpiryDate'
						--					  ,cv.VisaID
						--		from CandidateVisa cv with (nolock)
						--			where cv.CandidateID=cand.CandidateID	
						--	for xml PATH(''), type		
						--) ,'') as 'CandidateVisa'		   			  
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
															 ,redu.Major
															 ,redu.Minor
															 ,redu.IsGraduate
															 ,redu.Address1 as'InsAddress1'
															 ,zm.ZIPCode as'InsZIPCode'
															 ,redu.MedicalDegree as 'MedicalDegree'
															 ,concat(nullif(cm.CityName,''),+ ',' + sm.StateShortName,+ ',' + cnt.CountryShortName) as 'InsDisplayAddress'															 
						 						from ResumeEducation redu  with (nolock)
												left outer join ZIPCodeMaster zm with (nolock) on zm.ZIPCodeID=redu.ZIPCodeID
												left outer join CityMaster cm with (nolock) on cm.CityID=zm.CityID
												left outer join StateMaster sm with (nolock) on sm.StateID=cm.StateID
												left outer join CountryMaster cnt with (nolock) on cnt.CountryID=sm.CountryID
												where redu.ResumeID=cr.ResumeID
			  			 			  for xml PATH(''), type
						 			  ),'') as 'ResumeEducation'
									,cr.ResumeID as 'ResumeID'
						 			 ,isnull((select isnull((select sd.SkillDetailID
																	,sd.SkillsID
																	,sd.SkillID
																	,sd.SkillLevelID
																	,sd.LastUsed
																	,sd.YearsUsed
						 											,slm.SkillLevelName
																	,sm.SkillName  	
																	,rs.ResumeID											
						 									 from SkillDetail sd with (nolock)
																	LEFT JOIN 	SkillLevelMaster slm with (nolock) ON slm.SkillLevelID=sd.SkillLevelID	
																	LEFT JOIN 	SkillMaster sm with (nolock) ON sm.SkillID=sd.SkillID					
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
						
						--Up to this 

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
											  ,cv.VisaNote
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
							left outer join StateMaster sm with (nolock) on sm.StateID=crec.StateID and crec.CityID is  null
							left outer join CityMaster cm with (nolock) on cm.CityID=crec.CityID
							left outer join StateMaster csm with (nolock) on csm.StateID=cm.StateID 
								where crec.CandidateID=cand.CandidateID 
						for xml PATH('CandidateRelocationInfo'), type		
					) ,'') as 'CandidateRelocations'
					,isnull((select cref.CandidateRefID
									,cref.ContactPerson
									,cref.RefFromCompany
									,cref.Designation
									,cref.ContactNumber
									,cref.ExtensionNumber
									,cref.RefEmail
									,cref.YearsKnown
									,rtm.RefTypeText 
							 from CandidateReference cref with (nolock)
								 left outer join RefTypeMaster rtm with (nolock) on rtm.RefTypeID=cref.RefTypeID	
								where cref.CandidateID=cand.CandidateID 
					 for xml PATH('CandidateReferenceMetadata'), type		
					) ,'') as 'CandidateReferences'
					,isnull((select cpe.CandidatePastEmploymentID
									,cpe.EmployerName
									,cpe.StartDate
									,cpe.EndDate
									,cpe.Comments
									,cpe.Location
									,cpe.CandidateID
							from CandidatePastEmployment cpe with (nolock)
								where cpe.CandidateID=cand.CandidateID
								AND IsActive <> 1
					 for xml PATH('CandidatePastEmploymentMetadata'), type		
					) ,'') as 'CandidatePastEmployments'
					,isnull((select  ctr.CandidateTestID									
									,ctr.TestResult
									,ctr.Rating
									,ctr.Comment
									,ctr.CandidateID
									,ctr.TestName
									,CONVERT(varchar, ctr.TestDate, 101) AS TestDate
							from CandidateTestResult ctr with (nolock)
								where ctr.CandidateID=cand.CandidateID 
					 for xml PATH('CandidateTestResultMetadata'), type		
					) ,'') as 'CandidateTestResults'				
				 for xml PATH(''), type
				)as 'AdditionalInfo'	
				,(Select isnull((select top 1 cnr.Comment
							from CandidateNotRehireable cnr with (nolock)
								where cnr.CandidateID = cand.CandidateID  		
						 ) ,'') as 'Comment'
						 ,isnull(
								STUFF((SELECT ', ' + clm.ClientName 
								     FROM CandidateNotRehireable cnr with (nolock)
									 left outer join CandidateNotRehireableTxn  cnrt with (nolock) on cnrt.CandidateNotRehireableID=cnr.CandidateNotRehireableID
									  left outer join Clientmaster  clm with (nolock) on clm.ClientID=cnrt.ClientID
								     WHERE cnr.CandidateID = cand.CandidateID 
								     FOR XML PATH(''), TYPE)
								    .value('.','NVARCHAR(MAX)'),1,2,' '),'') NotRehireableClient
				 for xml PATH(''), type
				)as 'CurrentEmploymentInfo'					
		   from CandidateMaster cand with (nolock)	 
		   LEFT JOIN CandidateNotes CN ON CN.CandidateID = cand.CandidateID
		   LEFT JOIN CandidateReferral CR ON CR.CandidateID = cand.CandidateID
		   LEFT JOIN vw_HiredCandidateList hired ON hired.CandidateID = cand.CandidateID
		   LEFT JOIN  CandidateVisa CV with (nolock) ON CV.CandidateID=cand.CandidateID
		   LEFT JOIN VisaMaster VM with (nolock) ON VM.VisaID = CV.VisaID
			where cand.CandidateID=@ID
	 for xml PATH(''), type
	 )
	 
	 for xml path('CandidateResumeInformation')
 
	
	
	--IF EXISTS(select top 1 dcr.DisplayCandidateResumeID 	
	--										,dcr.HTMLResumeContent as HTMLResumeContent
	--								from DisplayCandidateResume dcr with (nolock)
	--							where dcr.CandidateID=@ID)
	--			BEGIN
					select top 1 dcr.DisplayCandidateResumeID 	
											,dcr.HTMLResumeContent as HTMLResumeContent
									from DisplayCandidateResume dcr with (nolock)
								where dcr.CandidateID=@ID
				--END	

			--Candidate Additional Emails
				select AdditionalEmailID,AdditionalEmail,AdditionalCandidateID=CandidateID from CandidateAdditionalEmail With(Nolock)
								
								where CandidateID=@ID			    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

