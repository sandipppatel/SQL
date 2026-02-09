	CREATE PROCEDURE [Usp_Candidate_Information]
	/*
Author		: HARESH KYADA
Updated On	: 06/10/2016
Description	: Fetch Details of Candidate...
Parameters	: Exec [Usp_Candidate_Information] 26727
--*/
	@CandidateID INT = 0	
AS
BEGIN
	BEGIN TRY
		BEGIN
			SET NOCOUNT ON
			IF OBJECT_ID('tempdb..#CandidateInfo') IS NOT NULL
				BEGIN
					DROP TABLE #CandidateInfo
				END 
			CREATE TABLE #CandidateInfo 
			(CandidateID INT
			,MultipleSelectionID INT
			,ActionTaken int 
			,ActionID INT
			,SubmissionStatus  INT
			,ShortlistedStatus INT
			,InterviewAppeal INT
			,InterviewResultID INT
			,IsOfferReceived INT	 
			,HiringStatusID INT	
			)

		INSERT INTO #CandidateInfo 
			(CandidateID 
			,MultipleSelectionID 
			,ActionTaken 
			,ActionID 
			,SubmissionStatus  
			,ShortlistedStatus 
			,InterviewAppeal 
			,InterviewResultID 
			,IsOfferReceived 	 
			,HiringStatusID 
			) 
			SELECT s.CandidateID,ms.MultipleSelectionID,ms.ActionTaken,ss.ActionID
				,sm.SubmissionStatus 
				,SrtM.ShortlistedStatus

				,im.InterviewAppeal
				,im.InterviewResultID

				,orm.IsOfferReceived

				,oam.HiringStatusID
	
				FROM MultipleSelection MS WITH(NOLOCK) 
					INNER JOIN Selection S WITH(NOLOCK)
						ON S.SelectionID=MS.SelectionID
					INNER JOIN SingleSelection ss WITH(NOLOCK) ON  ss.SelectionID=ms.SelectionID
		
					LEFT JOIN SubmissionTXN stxn WITH(NOLOCK) ON  stxn.MultipleSelectionID=ms.MultipleSelectionID
					LEFT JOIN SubmissionMaster sm WITH(NOLOCK) ON  sm.SubmissionID=stxn.SubmissionID
		
					LEFT JOIN ShortlistedMaster SrtM WITH(NOLOCK) ON  SrtM.MultipleSelectionID=ms.MultipleSelectionID
		
					LEFT JOIN InterviewTXN iTxn WITH(NOLOCK) ON  iTxn.MultipleSelectionID=ms.MultipleSelectionID
					LEFT JOIN InterviewMaster IM WITH(NOLOCK) ON  im.InterviewID=iTxn.InterviewID

					LEFT JOIN OfferReceivedTXN oTxn WITH(NOLOCK) ON  oTxn.MultipleSelectionID=ms.MultipleSelectionID
					LEFT JOIN OfferReceivedMaster ORM WITH(NOLOCK) ON  orm.OfferReceivedID=oTxn.OfferReceivedID

					LEFT JOIN OfferAcceptedTXN oaTxn WITH(NOLOCK) ON  oaTxn.MultipleSelectionID=ms.MultipleSelectionID
					LEFT JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON  oam.OfferAcceptedID=oaTxn.OfferAcceptedID
				WHERE s.CandidateID=@CandidateID
				ORDER BY ss.ActionID
	
			SELECT  
				CM.CandidateID
				,cm.FirstName
				,cm.LastName
				,cm.MiddleName
				,cm.Email
				,cm.Prefix
				,cm.Mobile
				,cm.Fax
				,cm.Home
				,cm.Work
				,cm.OtherPhoneNumber
				,cm.WorkExt
				,ProfileUpdatedOn=convert(VARCHAR(12),cm.ProfileUpdatedOn,101)
				,cm.VerifiedByEmail
				,cm.AdditionalInfo
				,Birthdate=convert(VARCHAR(12),cm.Birthdate,101)
				,am.Address1
				,city.CityName
				,sm.StateName
				,sm.StateShortName
				,com.CountryName
				,com.CountryShortName
				,zcm.ZIPCode
				,ResumeContent=dcr.HTMLResumeContent
				,RE.InstitutionName
				,RE.DegreeName
				,Re.EducationDetails
				,Re.PassingYear
				,EduAddress=RE.Address1
				,EduCity=cityE.CityName 
				,EduState=stateE.StateName
				,EduStateShortName=stateE.StateShortName
				,EduZipcode=EduZ.ZIPCode
				,ed.Notes
				,ed.TotalYears
				,ed.USExperience
				
				,cs.MinSalary
				,cs.MaxSalary
				,cs.IsNegotiable
				,ptm.PayRateTypeText
				,VisaExpiryDate=convert(VARCHAR(12),cv.VisaExpiryDate,101)
				,vm.VisaName
				,JSPM.JobSearchPriorityText
				,CreatedDate=convert(VARCHAR(12),cm.CreatedDate,101)
				,ModifiedDate=convert(VARCHAR(12),cm.ModifiedDate,101)
				,CreatedBy=createdby.DisplayUserName
				,ModifiedBy=modifiedby.DisplayUserName

				,Assessment=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=1)
				,Prospective=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=2)
				,ReadyToSubmit=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=3 and SubmissionStatus=1)
				,Submission=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=3 and SubmissionStatus=2)
				,ShortlistedPending=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=4 and ShortlistedStatus=0)
				,ShortlistedRejected=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=4 and ShortlistedStatus=1)
				,ShortlistedInterviewReceived=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=4 and ShortlistedStatus=2)
				,ShortlistedDeclined=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=4 and ShortlistedStatus=3)
		
		
				,InterviewPending=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=5 and InterviewResultID=1 and InterviewAppeal=1)
				,InterviewNotAttended=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=5 and InterviewResultID=2 and InterviewAppeal=2)
				,InterviewCompleted=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=5 and InterviewResultID=3 and InterviewAppeal=2)
				,InterviewFailed=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=5 and InterviewResultID=4 and InterviewAppeal=2)--reject from interview
				,InterviewCancelled=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=5 and InterviewResultID=5)
		
				,InterviewRequest=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=5 and InterviewAppeal=1 and InterviewAppeal=1)
				,InterviewAccepted=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=5 and InterviewAppeal=2 and InterviewAppeal=1)
				,InterviewNotAccepted=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=5 and InterviewAppeal=3 and InterviewResultID=1)
		
				,OfferReceived=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=6 and IsOfferReceived=1)
				,OfferReceivedDeclined=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=6 and IsOfferReceived=0)
		
				,OfferAcceptedInProgress=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=7 and HiringStatusID=1)
				,OfferAcceptedHired=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=7 and HiringStatusID=2)
				,OfferAcceptedNotHired=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=7 and HiringStatusID=3)

				,NotSubmitted=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=8 and ActionTaken=8)
				,Rejected=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=9 and ActionTaken=9)
				,Withdraw=(SELECT COUNT(0) FROM #CandidateInfo WHERE ActionID=10 and ActionTaken=10)

				FROM CandidateMaster CM 
					LEFT JOIN DisplayCandidateResume dcr ON DCR.CandidateID=cm.CandidateID
					left join CandidateResume CR WITH(NOLOCK) ON  CR.CandidateID=CM.CandidateID
					left join ResumeEducation RE WITH(NOLOCK) ON  RE.ResumeID=CR.ResumeID
					
					left join CandidateContactTxn cl WITH(NOLOCK) ON cl.CandidateID=cm.CandidateID
					left join AddressMaster AM WITH(NOLOCK) ON am.AddressID=cl.AddressID
					left join ZIPCodeMaster zcm WITH(NOLOCK) ON zcm.ZIPCodeID=am.ZIPCodeID
					left join CityMaster city WITH(NOLOCK) ON city.CityID=zcm.CityID
					left join StateMaster sm WITH(NOLOCK) ON sm.StateID=city.StateID
					left join CountryMaster com WITH(NOLOCK) ON com.CountryID=sm.CountryID
					
					left join ZIPCodeMaster EduZ WITH(NOLOCK) ON  EduZ.ZIPCodeID=RE.ZIPCodeID
					left join CityMaster cityE WITH(NOLOCK) ON  citye.CityID=eduz.CityID
					left join StateMaster stateE WITH(NOLOCK) ON stateE.StateID=cityE.StateID

					left join ResumeExperiences Rexp on rexp.ResumeID=cr.ResumeID
					left join ExperienceDetail ED on ed.ExperiencesID=Rexp.ExperiencesID
					left join CandidateSalary CS on cs.CandidateID=cm.CandidateID
					left join PayRateTypeMaster PTM on ptm.PayRateTypeID=cs.PayRateTypeID

					left join CandidateVisa CV on cv.CandidateID=cm.CandidateID
					left join VisaMaster VM on vm.VisaID=cv.VisaID
					left join CandidateJobSearchPriority CJSP on CJSP.CandidateID=cm.CandidateID
					left join JobSearchPriorityMaster JSPM on JSPM.JobSearchPriorityID=CJSP.JobSearchPriorityID

					left join UserMaster createdby WITH(NOLOCK) ON createdby.UserID=cm.CreatedBy
					left join UserMaster modifiedby WITH(NOLOCK) ON modifiedby.UserID=cm.ModifiedBy
					
				WHERE cm.CandidateID=@CandidateID
				
				select SD.YearsUsed,sd.LastUsed,sm.SkillName,slm.SkillLevelName from SkillDetail SD inner join SkillMaster SM on sm.SkillID=Sd.SkillID
				inner join SkillLevelMaster SLM on SLM.SkillLevelID=SD.SkillLevelID
				inner join ResumeSkills RS on RS.SkillsID=SD.SkillsID
				inner join CandidateResume CR on cr.ResumeID=RS.ResumeID
				and cr.CandidateID=@CandidateID

			DROP TABLE #CandidateInfo
		END
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

