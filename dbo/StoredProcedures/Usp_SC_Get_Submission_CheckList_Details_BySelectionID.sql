
CREATE PROCEDURE [Usp_SC_Get_Submission_CheckList_Details_BySelectionID] 
--	Author		: Haresh Kyada
--	CreatedOn	: 30 AUG 2020
--	Description	: Get All Recruitment level check list details by selection id
--	Parameters	: EXEC  [dbo].[Usp_SC_Get_Submission_CheckList_Details_BySelectionID]10940917

@SelectionID INT     = 0
AS
     BEGIN
		BEGIN TRY
			SET NOCOUNT ON;
		    SELECT SC.SubmissionConfirmationChecklistTxnID
				,Sc.SelectionID
				,IsEachPositionDiscussed
				,IsDateOfEmployementVerified
				,IsEmployersVerified
				,IsEducationVerified
				,HighestDegreeID
				,HaveCopyOfHighestDegree
				,ReasonForChange
				,ReasonForChangeText
				,IsLookingForChangeLong
				,LookingForChangeNotes
				,HaveYouBeenInterviewing
				,InterviewJobType
				,IsExpectingOfferSoon
				,OfferJobType
				,InterviewedInLast3Month
				,InterviewedInLast3MonthForType=Inv.JobTypeID
				,InterviewForPostion
				,IsInterviewWithClient
				,InterviewResult
				,InterviewResultText
				,HaveWorkedFortheclient
				,WorkedForType=WFC.JobTypeID
				,ManagerName
				,AnyRestriction
				,AnyRestrictionText
				,CandidateBirthdate=Cm.Birthdate
				,CanBirthdate=Sc.Birthdate
				,PartialSSN
                ,IsReadyToDriveDistance
                ,PlanToCommute
                ,UnderstandContractPostion
                ,RateResponse
                ,RateResponseText
                ,IntrestedInHealthBenefit
                ,IntrestedDentalBenefit
                ,Intrested401kBenefit
                ,VoluntraryBenefits
                ,InterviewNotice
                ,InterviewNoticeText
                ,TimeToStartText
                ,IsSponsorshipRequired
                ,CV.VisaID
                ,Cv.VisaExpiryDate 
                ,IsAuthorizeToWorkInUs
                ,SC.CreatedBy
                ,CreateDate
                ,Sc.ModifiedBy
                ,SC.ModifiedDate
                ,SC.CompanyID
				,IsRightToRepresentReceived
				,IsRightToRepresentSent
				,IsAuthorizeText
				,SC.SummaryNotes
				,IsBestNumberToReach
				,BestTimeToReach
				,IsEmailCorrect
				,IsRequestForReference
				,RemotePosition
				,RelocationPosition
				,IsVerifiedGapInEmployment
				,IsCommunicationByEmail
				,IsCommunicationByPhone
				,IsCommunicationBySMS	
				,VDSC.VeteranDisclosureID
				,VDSC.VeteranStatusID	
				,VODSC.DisabilityID
				,VODSC.SupportContactName
				,VODSC.SupportContactPhone
				,VODSC.Relationship
				,VODSC.SupportContactEmail
				,VODSC.IsAuthorizeToDiscuss
            FROM [dbo].SubmissionConfirmationChecklistTxn SC WITH (NOLOCK)
            LEFT JOIN [dbo].[EducationVerificationDtlAtSubmissionChkl] Edu WITH (NOLOCK) 
				ON SC.SubmissionConfirmationChecklistTxnID = Edu.SubmissionConfirmationChecklistTxnID
            LEFT JOIN InterviewDtlAtSubmissionChkl Inv WITH (NOLOCK) 
				ON SC.SubmissionConfirmationChecklistTxnID = Inv.SubmissionConfirmationChecklistTxnID
            LEFT JOIN JobChangeDtlAtSubmissionChkl JC WITH (NOLOCK) 
				ON SC.SubmissionConfirmationChecklistTxnID = JC.SubmissionConfirmationChecklistTxnID
            LEFT JOIN BenefitsDtlAtSubmissionChkl BNF WITH (NOLOCK) 
				ON SC.SubmissionConfirmationChecklistTxnID = BNF.SubmissionConfirmationChecklistTxnID
            LEFT JOIN SponsershipDtlAtSubmissionChkl SPN WITH (NOLOCK) 
				ON SC.SubmissionConfirmationChecklistTxnID = SPN.SubmissionConfirmationChecklistTxnID
            LEFT JOIN WorkedforClientDtlAtSubmissionChkl WFC WITH (NOLOCK) 
				ON SC.SubmissionConfirmationChecklistTxnID = WFC.SubmissionConfirmationChecklistTxnID
			LEFT JOIN VeteranDisclosureAtSubmissionChecklist VDSC WITH (NOLOCK) 
				ON VDSC.SubmissionConfirmationChecklistTxnID = SC.SubmissionConfirmationChecklistTxnID
			LEFT JOIN VoluntaryDisclosureAtSubmissionChecklist VODSC WITH (NOLOCK) 
				ON VODSC.SubmissionConfirmationChecklistTxnID = SC.SubmissionConfirmationChecklistTxnID
			LEFT JOIN Selection S WITH (NOLOCK) 
				ON SC.SelectionID=S.SelectionID
			LEFT JOIN CandidateVisa CV WITH (NOLOCK) 
				ON CV.CandidateID=S.CandidateID
			LEFT JOIN CandidateMaster CM WITH (NOLOCK) 
				ON S.CandidateID=CM.CandidateID
            WHERE SC.SelectionID = @SelectionID;

            SELECT  DISTINCT 
				SkillGridID,
                Skill AS SkillName,
                SkillDuration AS DurationUsed,
                SkillUsed AS WaySkillUsed
            FROM SkillGridTxn GN WITH (NOLOCK)
				LEFT JOIN SubmissionConfirmationChecklistTxn SCTxn WITH (NOLOCK) 
					ON GN.SubmissionConfirmationChecklistTxnID = SCTxn.SubmissionConfirmationChecklistTxnID
            WHERE SCTxn.SelectionID = @SelectionID;

            SELECT GapNotes AS GapText,
				GapNotesID
            FROM GapNotesTxn GN WITH (NOLOCK)
				LEFT JOIN SubmissionConfirmationChecklistTxn SCTxn WITH (NOLOCK) 
					ON GN.SubmissionConfirmationChecklistTxnID = SCTxn.SubmissionConfirmationChecklistTxnID
            WHERE SCTxn.SelectionID = @SelectionID;
		
			
			SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

