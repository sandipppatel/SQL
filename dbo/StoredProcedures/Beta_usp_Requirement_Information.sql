
CREATE PROCEDURE [Beta_usp_Requirement_Information]
	/*
Author		: HARESH KYADA
Updated On	: 06/10/2016
Description	: Fetch Details of requirement...
Parameters	: Exec [Usp_Requirement_Information] 26727
--*/
	@RequirementID INT = 0	
AS
BEGIN
	BEGIN TRY
		BEGIN
			SET NOCOUNT ON
			IF OBJECT_ID('tempdb..#RequirementInfo') IS NOT NULL
				BEGIN
					DROP TABLE #RequirementInfo
				END 
			CREATE TABLE #RequirementInfo 
			(RequirementID INT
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

		INSERT INTO #RequirementInfo 
			(RequirementID 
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
			SELECT s.RequirementID,ms.MultipleSelectionID,ms.ActionTaken,ss.ActionID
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
				WHERE RequirementID=@RequirementID 
				ORDER BY ss.ActionID
	
			SELECT  
				RM.RequirementID
				,rm.RequirementCode
				,rm.SubjectLine
				,rm.Slots
				,rm.PositionsOpened
				,rm.ActualRequirement
				,rm.ClientJobCode
				,RequirementOpenDate=convert(VARCHAR(12),rm.RequirementOpenDate,101)
				,RequirementCloseTentativeDate=convert(VARCHAR(12),rm.RequirementCloseTentativeDate,101)
				,rm.DueDate
				,rm.RequirementJobDescription
				,rm.RequirementDuration
				,Category.CategoryName
				,jtm.JobTitleText
				,am.Address1
				,cm.CityName
				,sm.StateName
				,sm.StateShortName
				,com.CountryName
				,com.CountryShortName
				,zcm.ZIPCode
				,client.ClientName
				,VMSManagerName=cct.ClientContactName
				,VMSEmail=cct.Email
				,VMSContactNumber=cct.ContactNumber
				,rr.BillRateFromClient
				,rr.PayRateToCandidate
				,ptm.PayRateTypeText
				,rmn.RequirementMarketingNoteText
				,JT.JobTypeText
				,Staatus.StatusName
				,vm.VisaName
				,rss.RequirementShiftTimingFrom
				,rss.RequirementShiftTimingTo
				,rss.RequirementHoursPerWeek
				,rs.MandatorySkill1
				,rs.MandatorySkill2
				,rs.MandatorySkill3
				,rs.MandatorySkill4
				,InterviewStartDate=convert(VARCHAR(12),RID.InterviewStartDate,101)
				,InterviewEndDate=convert(VARCHAR(12),rid.InterviewEndDate,101)
				,AccountManagerName=AccountManager.DisplayUserName
				,TeamLeadName=TeamLead.DisplayUserName

				,PriorityDateFrom=convert(VARCHAR(12),pr.PriorityDateFrom,101)
				,PriorityDateTo=convert(VARCHAR(12),pr.PriorityDateTo,101)
				,pr.IsPriority

				,CreatedDate=convert(VARCHAR(12),rm.CreatedDate,101)
				,ModifiedDate=convert(VARCHAR(12),rm.ModifiedDate,101)
				,CreatedBy=createdby.DisplayUserName
				,ModifiedBy=modifiedby.DisplayUserName

				,Assessment=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=1)
				,Prospective=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=2)
				,ReadyToSubmit=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=3 and SubmissionStatus=1)
				,Submission=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=3 and SubmissionStatus=2)
				,ShortlistedPending=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=4 and ShortlistedStatus=0)
				,ShortlistedRejected=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=4 and ShortlistedStatus=1)
				,ShortlistedInterviewReceived=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=4 and ShortlistedStatus=2)
				,ShortlistedDeclined=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=4 and ShortlistedStatus=3)
		
		
				,InterviewPending=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=5 and InterviewResultID=1 and InterviewAppeal=1)
				,InterviewNotAttended=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=5 and InterviewResultID=2 and InterviewAppeal=2)
				,InterviewCompleted=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=5 and InterviewResultID=3 and InterviewAppeal=2)
				,InterviewFailed=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=5 and InterviewResultID=4 and InterviewAppeal=2)--reject from interview
				,InterviewCancelled=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=5 and InterviewResultID=5)
		
				,InterviewRequest=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=5 and InterviewAppeal=1 and InterviewAppeal=1)
				,InterviewAccepted=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=5 and InterviewAppeal=2 and InterviewAppeal=1)
				,InterviewNotAccepted=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=5 and InterviewAppeal=3 and InterviewResultID=1)
		
				,OfferReceived=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=6 and IsOfferReceived=1)
				,OfferReceivedDeclined=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=6 and IsOfferReceived=0)
		
				,OfferAcceptedInProgress=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=7 and HiringStatusID=1)
				,OfferAcceptedHired=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=7 and HiringStatusID=2)
				,OfferAcceptedNotHired=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=7 and HiringStatusID=3)

				,NotSubmitted=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=8 and ActionTaken=8)
				,Rejected=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=9 and ActionTaken=9)
				,Withdraw=(SELECT COUNT(0) FROM #RequirementInfo WHERE ActionID=10 and ActionTaken=10)

				FROM RequirementMaster RM 
					left join JobTitleMaster JTM WITH(NOLOCK) ON jtm.JobTitleID=rm.JobTitleID
					left join RequirementLocation RL WITH(NOLOCK) ON rl.RequirementID=rm.RequirementID
					left join AddressMaster AM WITH(NOLOCK) ON am.AddressID=rl.AddressID
					left join ZIPCodeMaster zcm WITH(NOLOCK) ON zcm.ZIPCodeID=am.ZIPCodeID
					left join CityMaster cm WITH(NOLOCK) ON cm.CityID=zcm.CityID
					left join StateMaster sm WITH(NOLOCK) ON sm.StateID=cm.StateID
					left join CountryMaster com WITH(NOLOCK) ON com.CountryID=sm.CountryID
					inner join ClientMaster client WITH(NOLOCK) ON client.ClientID=rm.ClientID

					left join JobTypeMaster JT WITH(NOLOCK) ON jt.JobTypeID=rm.JobTypeID
					left join CategoryMaster Category WITH(NOLOCK) ON Category.CategoryID=rm.CategoryID
					left join RequirementVMSManager rvm WITH(NOLOCK) ON rvm.RequirementID=rm.RequirementID
					left join ClientContactTxn cct WITH(NOLOCK) ON cct.ClientContactTxnID=rvm.ClientContactTxnID
					left join RequirementRate RR WITH(NOLOCK) ON rr.RequirementID=rm.RequirementID
					left join PayRateTypeMaster PTM WITH(NOLOCK) ON ptm.PayRateTypeID=rr.PayRateTypeID
					left join RequirementMarketingNote RMN WITH(NOLOCK) ON RMN.RequirementID=rm.RequirementID
					left join RequirementStatusTxn RST WITH(NOLOCK) ON rst.RequirementID=rm.RequirementID
					left join StatusMaster Staatus WITH(NOLOCK) ON Staatus.StatusID=rst.StatusID
					left join RequirementVisa rv WITH(NOLOCK) ON rv.RequirementID=rm.RequirementID
					left join VisaMaster vm WITH(NOLOCK) ON vm.VisaID=rv.VisaID
					left join RequirementShiftTimings RSS WITH(NOLOCK) ON rss.RequirementID=rm.RequirementID
					left join RequirementSkill RS WITH(NOLOCK) ON rs.RequirementID=rm.RequirementID
					left join RequirementInterviewDates RID WITH(NOLOCK) ON rid.RequirementID=rm.RequirementID
					left join RequirementUserTxn RUT WITH(NOLOCK) ON rut.RequirementID=rm.RequirementID
					left join UserMaster AccountManager WITH(NOLOCK) ON AccountManager.UserID=rut.AccountManager
					left join UserMaster TeamLead WITH(NOLOCK) ON TeamLead.UserID=rut.TeamLead

					left join UserMaster createdby WITH(NOLOCK) ON createdby.UserID=rm.CreatedBy
					left join UserMaster modifiedby WITH(NOLOCK) ON modifiedby.UserID=rm.ModifiedBy
					left join (
						SELECT RequirementID,PriorityDateFrom,PriorityDateTo,IsPriority 
							FROM RequirementPriorityStartDate WITH(NOLOCK) where IsPriority=1 AND  RequirementID=@RequirementID			
					) PR ON pr.RequirementID=rm.RequirementID
				WHERE rm.RequirementID=@RequirementID


		
	--exec Beta_Usp_Requirement_GetComment_Details @RequirementID
	--exec Beta_Usp_Requirement_GetKeywords_Details @RequirementID
	

	SELECT CHMM.ClientHiringManagerName,chmm.Email,chmm.Phone,Fax,Extension FROM RequirementHiringManagerTxn rhtm 
		INNER JOIN ClientHiringManagerMaster chmm ON rhtm.ClientHiringManagerID=chmm.ClientHiringManagerID
	WHERE RequirementID=@RequirementID

	--exec Beta_Usp_Requirement_GetOtherLocation @RequirementID

	
	DROP TABLE #RequirementInfo

		
		--Hiring Manager
		--Job Type 
		--Start Date
		--Req. Manager
		--Duration
		--Client Bill Rate
		--End Date 
		--:Priority
		--job desc
		--VMS Manager
		--VMS Contact No.
		--VMS Email
		--VMS Fax No.
		--Status 
		--Subject
		--Job Location
		--No Of Resume Submit

		--Contact No.
		--State
		--City
		--Zip
		--Email
		--Fax No.
		--Visa Status
		--Disp. Pay Rate 
		--No. Of Position
		--Due Date : 
		--Candidate Pay Rate
		--Comm Skill
		--U S Exp.
		--Total Exp.
		--Annouce Date: 
			
			
		END
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

