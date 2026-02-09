CREATE PROCEDURE [Beta_usp_Delete_CandidateAccount] 
--- =========================================================
--Author		: Sandip Patel.
--Created On	: 05/09/2019
--Description	: Delete the Candiate hole Data from SP
--Parameters	: EXEC  [dbo].[Beta_usp_Delete_CandidateAccount] 
--- =========================================================
--Change History
--Sr,No         Name               Date                 CAB ID/Reason                                                        Changes 
--1)       Sunil Jadhav         28 Aug 2023      New Table [SkillDetailPriorityLevel] for AI Module       Delete  SkillDetailID from SkillDetailPriorityLevel befor SkillDetail
--1)       Sunil Jadhav         25 SEP 2023      New Table CandidateProfessionalExperienceDetails ,        Delete  SkillDetailID from SkillDetailPriorityLevel befor SkillDetail
--                                                      CandidateProfessionalSummaryDetails      
--=============================================
--DECLARE
 @Email Varchar(250) = NULL
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
    DECLARE @CandidateID INT = 0 
    SELECT @CandidateID = CandidateID FROM CandidateMaster WITH(NOLOCK) WHERE EMAIL  = @Email

		  IF NOT EXISTS(Select 1 from OfferAcceptedTXN WITH(NOLOCK) WHERE MultipleSelectionID in (Select MultipleSelectionID from MultipleSelection  WITH(NOLOCK) WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID)))
		  BEGIN

				Delete  from CandidateCallConversationTxn  WHERE CandidateID = @CandidateID
				Delete  from CandidateRegistrationCodeTxn  WHERE CandidateID = @CandidateID
				Delete  from CandidateRequirementActivityTxn  WHERE CandidateID = @CandidateID
				Delete  from DisplayCandidateResume  WHERE CandidateID = @CandidateID
				Delete  from CandidateNotRehireableTXN  WHERE CandidateNotRehireableID IN (Select CandidateNotRehireableID from CandidateNotRehireable  WITH(NOLOCK) WHERE CandidateID = @CandidateID)  
				Delete  from CandidateNotRehireable  WHERE CandidateID = @CandidateID
				Delete  from CandidateAvailability  WHERE CandidateID = @CandidateID
				Delete  from CandidateSalary  WHERE CandidateID = @CandidateID
				Delete  from Revert_candIDList  WHERE CandidateID = @CandidateID
				Delete  from CandidateRating  WHERE CandidateID = @CandidateID

				DELETE FROM  [SkillDetailWaySkillUsed] WHERE SkillDetailID IN (SELECT SkillDetailID from SkillDetail  WHERE SkillsID IN (Select SkillsID from ResumeSkills  WITH(NOLOCK) WHERE ResumeID IN (Select ResumeID from CandidateResume  WITH(NOLOCK) WHERE CandidateID = @CandidateID)))
				DELETE FROM  [SkillDetailPriorityLevel] WHERE SkillDetailID IN (SELECT SkillDetailID from SkillDetail  WHERE SkillsID IN (Select SkillsID from ResumeSkills  WITH(NOLOCK) WHERE ResumeID IN (Select ResumeID from CandidateResume  WITH(NOLOCK) WHERE CandidateID = @CandidateID)))
				Delete  from SkillDetail  WHERE SkillsID IN (Select SkillsID from ResumeSkills  WITH(NOLOCK) WHERE ResumeID IN (Select ResumeID from CandidateResume  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from ResumeSkills  WHERE ResumeID IN (Select ResumeID from CandidateResume  WHERE CandidateID = @CandidateID)

				
				Delete  from ExperienceJobTitle  WHERE ExperienceDetailID IN (Select ExperienceDetailID from ExperienceDetail  WHERE ExperiencesID IN (SELECT ExperiencesID from ResumeExperiences WITH(NOLOCK) WHERE ResumeID IN (Select ResumeID from CandidateResume  WITH(NOLOCK) WHERE CandidateID = @CandidateID)))
				Delete  from ExperienceDetail  WHERE ExperiencesID IN (SELECT ExperiencesID from ResumeExperiences WITH(NOLOCK) WHERE ResumeID IN (Select ResumeID from CandidateResume  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				
				DELETE from  CandidateProfessionalExperienceDetails WHERE ExperiencesID IN (SELECT ExperiencesID from ResumeExperiences  WHERE ResumeID IN (Select ResumeID from CandidateResume  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from ResumeExperiences  WHERE ResumeID IN (Select ResumeID from CandidateResume  WITH(NOLOCK) WHERE CandidateID = @CandidateID)

				Delete  from SubmissionComment  WHERE SubmissionID IN (Select SubmissionID from SubmissionMaster  WITH(NOLOCK) WHERE ResumeID IN (Select ResumeID from SubmissionResume  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from SubmissionByUser  WHERE SubmissionID IN (Select SubmissionID from SubmissionMaster  WITH(NOLOCK) WHERE ResumeID IN (Select ResumeID from SubmissionResume  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from SubmissionAccountManagerComment  WHERE SubmissionID IN (Select SubmissionID from SubmissionMaster  WITH(NOLOCK) WHERE ResumeID IN (Select ResumeID from SubmissionResume  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from SubmissionTXN  WHERE SubmissionID IN (Select SubmissionID from SubmissionMaster WITH(NOLOCK)  WHERE ResumeID IN (Select ResumeID from SubmissionResume  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from SubmissionMaster  WHERE ResumeID IN (Select ResumeID from SubmissionResume  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from SubmissionResume  WHERE CandidateID = @CandidateID


				Delete  from ResumeEducation  WHERE ResumeID IN (Select ResumeID from CandidateResume  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from CandidateResume  WHERE CandidateID = @CandidateID
				Delete  from Revert_Candidate_ZipCode  WHERE CandidateID = @CandidateID

				Delete  from CandidateProfileImage  WHERE CandidateID = @CandidateID
				Delete  from CandidateVisa  WHERE CandidateID = @CandidateID
				Delete  from CandidateBackGroundCheck  WHERE CandidateID = @CandidateID
				Delete  from CandidateTravel  WHERE CandidateID = @CandidateID
				Delete  from CandidateTestResult  WHERE CandidateID = @CandidateID

				Delete  from CandidateReference  WHERE CandidateID = @CandidateID
				Delete  from CandidateMarriageStatus  WHERE CandidateID = @CandidateID
				Delete  from CandidateJobtypeTxn  WHERE CandidateID = @CandidateID
				Delete  from CandidateJobSearchPriority  WHERE CandidateID = @CandidateID
				Delete  from CandidateFlag  WHERE CandidateID = @CandidateID
				Delete  from CandidateAdditionalEmail  WHERE CandidateID = @CandidateID

				Delete  from CandidatePastEmploymentAddressTxn  WHERE  CandidatePastEmploymentID in (Select CandidatePastEmploymentID from CandidatePastEmployment  WHERE CandidateID = @CandidateID)
				Delete  from CandidatePastEmployment  WHERE CandidateID = @CandidateID


				Delete  from EmailToCandidateResendFlag WHERE EmailToCandidateTxnID in (Select EmailToCandidateTxnID from EmailToCandidateTxn  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from EmailToCandidateReadFlag WHERE EmailToCandidateTxnID in (Select EmailToCandidateTxnID from EmailToCandidateTxn  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from EmailToCandidateBounceFlag WHERE EmailToCandidateTxnID in (Select EmailToCandidateTxnID from EmailToCandidateTxn  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from EmailSendReceiveTxn WHERE EmailToCandidateTxnID in (Select EmailToCandidateTxnID from EmailToCandidateTxn  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from EmailToCandidateTxn  WHERE CandidateID = @CandidateID

				Delete  from CandidateRelocation  WHERE CandidateID = @CandidateID
				Delete  from RTNCloudNotification  WHERE CandidateID = @CandidateID
				--Delete  from CandidateVisaLog  WHERE CandidateID = @CandidateID
				Delete  from CandidateReferenceEmail  WHERE CandidateID = @CandidateID

				DELETE from CandidateProfessionalSummaryDetails WHERE CandidateID  =@CandidateID

				Delete  from EmailReceiveFromSvcCandidate  WHERE CandidateID = @CandidateID
				Delete  from SMSMaster  WHERE CandidateID = @CandidateID
				Delete  from RequirementSocialShare  WHERE CandidateID = @CandidateID
				Delete  from CandidateRepliedWith  WHERE CandidateID = @CandidateID
				Delete  from CandidateTestResultKenexa  WHERE CandidateID = @CandidateID
				Delete  from CloudNotification  WHERE CandidateID = @CandidateID
				Delete  from CandidateContactTxn  WHERE CandidateID = @CandidateID
				Delete  from CandidateNotes  WHERE CandidateID = @CandidateID
				Delete  from CandidateReferral  WHERE CandidateID = @CandidateID
				Delete  from CandidateAppVerification  WHERE CandidateID = @CandidateID
				Delete  from ConsultantWorkDtl  WHERE CandidateID = @CandidateID
				--Delete  from SendCodeExpiry  WHERE CandidateID = @CandidateID
				Delete  from CandidateNotificationOnOff  WHERE CandidateID = @CandidateID
				Delete  from ProfileCreationFromAttachmentEmailRcvSvr  WHERE CandidateID = @CandidateID
				Delete  from ContractCompletionSendMail  WHERE CandidateID = @CandidateID
				Delete  from CandidatePortal  WHERE CandidateID = @CandidateID
				Delete  from Revert_selectionCand  WHERE CandidateID = @CandidateID
				Delete  from CandidateSearchHistory  WHERE CandidateID = @CandidateID
				Delete  from CandidateTokenTxn  WHERE CandidateID = @CandidateID



				----------- Candidate based on selectionId -----------------
				Delete  from CandidateCRA  WHERE SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from IncentiveConfirmationTxn  WHERE SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from AMInterviewLevelChecklist  WHERE SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from AMOfferAcceptedLevelChecklist  WHERE SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from SubmissionConfirmedDetail  WHERE SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from IntensityDetailSelection  WHERE SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from SelectionUserLogTxn  WHERE SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from EventsFollowUp  WHERE SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID)

				Delete  from JobChangeDtlAtSubmissionChkl  WHERE SubmissionConfirmationChecklistTxnID in (SELECT SubmissionConfirmationChecklistTxnID FROM SubmissionConfirmationChecklistTxn SC  WITH(NOLOCK) Where SC.SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from WorkedforClientDtlAtSubmissionChkl  WHERE SubmissionConfirmationChecklistTxnID in (SELECT SubmissionConfirmationChecklistTxnID FROM SubmissionConfirmationChecklistTxn SC  WITH(NOLOCK) Where SC.SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from InterviewDtlAtSubmissionChkl  WHERE SubmissionConfirmationChecklistTxnID in (SELECT SubmissionConfirmationChecklistTxnID FROM SubmissionConfirmationChecklistTxn SC WITH(NOLOCK)  Where SC.SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from SkillGridTxn  WHERE SubmissionConfirmationChecklistTxnID in (SELECT SubmissionConfirmationChecklistTxnID FROM SubmissionConfirmationChecklistTxn SC  WITH(NOLOCK) Where SC.SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from BenefitsDtlAtSubmissionChkl  WHERE SubmissionConfirmationChecklistTxnID in (SELECT SubmissionConfirmationChecklistTxnID FROM SubmissionConfirmationChecklistTxn SC  WITH(NOLOCK) Where SC.SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from SponsershipDtlAtSubmissionChkl  WHERE SubmissionConfirmationChecklistTxnID in (SELECT SubmissionConfirmationChecklistTxnID FROM SubmissionConfirmationChecklistTxn SC  WITH(NOLOCK) Where SC.SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from GapNotesTxn  WHERE SubmissionConfirmationChecklistTxnID in (SELECT SubmissionConfirmationChecklistTxnID FROM SubmissionConfirmationChecklistTxn SC  WITH(NOLOCK) Where SC.SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from EducationVerificationDtlAtSubmissionChkl  WHERE SubmissionConfirmationChecklistTxnID in (SELECT SubmissionConfirmationChecklistTxnID FROM SubmissionConfirmationChecklistTxn SC  WITH(NOLOCK) Where SC.SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from SubmissionConfirmationChecklistTxn  WHERE SelectionID in (SELECT SelectionID FROM Selection  WHERE CandidateID = @CandidateID)

				Delete  from CandidateFollowUp  WHERE SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from OnboardingResumeAndDataFormTxn  WHERE SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from AMSubmissionLevelChecklist  WHERE SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
 
				---- Candidate Stages Wise (MultipleSelectionID) ---------------

				Delete  from ShortlistedMaster  WHERE MultipleSelectionID in (Select MultipleSelectionID from MultipleSelection  WITH(NOLOCK) WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from WithdrawMaster  WHERE MultipleSelectionID in (Select MultipleSelectionID from MultipleSelection  WITH(NOLOCK) WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from RejectedMaster  WHERE MultipleSelectionID in (Select MultipleSelectionID from MultipleSelection  WITH(NOLOCK) WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from NotSubmittedMaster  WHERE MultipleSelectionID in (Select MultipleSelectionID from MultipleSelection  WITH(NOLOCK) WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from AnnualIncentiveApprovedTxn  WHERE MultipleSelectionID in (Select MultipleSelectionID from MultipleSelection  WITH(NOLOCK) WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from IncentiveConfirmation  WHERE MultipleSelectionID in (Select MultipleSelectionID from MultipleSelection  WITH(NOLOCK) WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))

				DECLARE @ProspectiveID INT = 0 
				Select @ProspectiveID = ProspectiveID from ProspectiveTXN  WHERE MultipleSelectionID in (Select MultipleSelectionID from MultipleSelection  WITH(NOLOCK) WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))

				Delete  from CandidateBackGroundCheck WHERE ProspectiveID = @ProspectiveID
				Delete  from ProspectiveVendor WHERE ProspectiveID = @ProspectiveID
				Delete  from ProspectiveTXN  WHERE MultipleSelectionID in (Select MultipleSelectionID from MultipleSelection  WITH(NOLOCK) WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from ProspectiveMaster WHERE ProspectiveID = @ProspectiveID
 

				DECLARE @SubmissionID INT = 0 
				Select @SubmissionID = SubmissionID from SubmissionTXN  WHERE MultipleSelectionID in (Select MultipleSelectionID from MultipleSelection  WITH(NOLOCK) WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))

				Delete  from SubmissionComment WHERE SubmissionID = @SubmissionID
				Delete  from SubmissionByUser WHERE SubmissionID = @SubmissionID
				Delete  from SubmissionAccountManagerComment WHERE SubmissionID = @SubmissionID
				Delete  from SubmissionTXN  WHERE MultipleSelectionID in (Select MultipleSelectionID from MultipleSelection  WITH(NOLOCK) WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from SubmissionMaster WHERE SubmissionID = @SubmissionID

				DECLARE @InterviewID INT = 0 
				Select @InterviewID = InterviewID from InterviewTXN WHERE MultipleSelectionID in (Select MultipleSelectionID from MultipleSelection  WITH(NOLOCK) WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))

				Delete  from InterviewReminder WHERE InterviewID = @InterviewID 
				Delete  from InterviewReferenceDocument WHERE InterviewID = @InterviewID 
				Delete  from InterviewPhoneTxn WHERE InterviewID = @InterviewID 
				Delete  from InterviewNotes WHERE InterviewID = @InterviewID 
				Delete  from TempInterviewdetail WHERE InterviewID = @InterviewID 
				Delete  from InterviewDressCode WHERE InterviewID = @InterviewID 
				Delete  from InterviewDetail WHERE InterviewID = @InterviewID 
				Delete  from FeedbackFromClient WHERE InterviewID = @InterviewID 
				Delete  from FeedbackFromCandidate WHERE InterviewID = @InterviewID 
				Delete  from InterviewLocation WHERE InterviewID = @InterviewID 

				Delete  from InterviewTXN WHERE MultipleSelectionID in (Select MultipleSelectionID from MultipleSelection  WITH(NOLOCK) WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from InterviewMaster WHERE InterviewID = @InterviewID 


				DECLARE @OfferReceivedID INT = 0 
				Select @OfferReceivedID = OfferReceivedID from OfferReceivedTXN  WHERE MultipleSelectionID in (Select MultipleSelectionID from MultipleSelection  WITH(NOLOCK) WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))

				Delete  from OfferReceivedInformation WHERE OfferReceivedID = @OfferReceivedID
				Delete  from OfferReceivedTXN WHERE MultipleSelectionID in (Select MultipleSelectionID from MultipleSelection  WITH(NOLOCK) WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				Delete  from OfferReceivedMaster WHERE OfferReceivedID = @OfferReceivedID



				Delete  from MultipleSelection  WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from SingleSelection  WHERE  SelectionID in (SELECT SelectionID FROM Selection  WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				Delete  from Selection  WHERE CandidateID = @CandidateID

				Delete  from CandidateMaster  WHERE CandidateID = @CandidateID

				    Select 'Delete successfully'
		  END
		  ELSE 
		  BEGIN
				    Select 'Candidate may be on hired stage!'
		  END 
  

	   SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

