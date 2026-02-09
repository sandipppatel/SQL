CREATE PROCEDURE [dbo].[Beta_usp_Get_SubmissionCheckListDetailsBySelectionID]             
-- Author  : Sweta Rana            
-- CreatedOn : 10-6-2019            
-- Description : Get All Recruitment level check list details by selection id            
-- Parameters : EXEC  [dbo].[Beta_usp_Get_SubmissionCheckListDetailsBySelectionID]1,10940917            
            
--Change History ----------------------------------------------------------------------------            
--SrNo.   Changed by    Changed Date    Desc.            
--1.            Sweta Rana    9-Nov-2023     CAB 10013 added new fields to select ThoughtsAboutRole,AccomplishmentOfSkill,IntiativesInrole,ReasonToWorkWithClient,CompanyMissionAppeal            
----------------------------------------------------------------------------------------------            
            
@CompanyID   TINYINT = 0,            
@SelectionID INT     = 0            
AS            
     BEGIN            
         BEGIN TRY            
             SET NOCOUNT ON;            
  --IF EXISTS(SELECT 1 FROM  SubmissionConfirmationChecklistTxn S WITH(NOLOCK) WHERE S.SelectionID=@SelectionID)            
  --BEGIN            
             SELECT SC.SubmissionConfirmationChecklistTxnID,            
                    Sc.[SelectionID],            
                    [IsEachPositionDiscussed],            
                    [IsDateOfEmployementVerified],            
                    [IsEmployersVerified],            
                    [IsEducationVerified] AS IseducationVerified,            
                    HighestDegreeID AS HighestDegree,            
                    [HaveCopyOfHighestDegree],            
                    [ReasonForChange] AS ChangeReason,            
                    [ReasonForChangeText],            
                    [IsLookingForChangeLong],            
                    [LookingForChangeNotes],            
                    [HaveYouBeenInterviewing],            
                    [InterviewJobType],            
                    [IsExpectingOfferSoon],            
                    [OfferJobType],            
                    [InterviewedInLast3Month],            
                    Inv.JobTypeID AS [InterviewedInLast3MonthForType],            
                    [InterviewForPostion],            
                    [IsInterviewWithClient],            
                    [InterviewResult],            
                    [InterviewResultText],            
                    [HaveWorkedFortheclient],            
                    WFC.JobTypeID AS [WorkedForType],            
                    [ManagerName],            
                    [AnyRestriction],            
                    [AnyRestrictionText],            
                    Sc.Birthdate as CandidateBirthdate,            
    Sc.Birthdate as CanBirthdate,            
                    [PartialSSN],            
                    [IsReadyToDriveDistance],            
                    [PlanToCommute],            
                    [UnderstandContractPostion],            
                    [RateResponse],            
                    [RateResponseText],            
                    [IntrestedInHealthBenefit],            
                    [IntrestedDentalBenefit],            
                    [Intrested401kBenefit],            
                    [VoluntraryBenefits] AS Voluntarybenefits,            
                    [InterviewNotice],            
                    [InterviewNoticeText],            
                    [TimeToStartText],            
                    [IsSponsorshipRequired],            
                    CV.VisaID as  [VisaStatus],            
                    Cv.VisaExpiryDate as  [SponsorshipExpireDate],            
                    [IsAuthorizeToWorkInUs],            
                    SC.[CreatedBy],            
                    [CreateDate],            
                    Sc.[ModifiedBy],            
                    SC.[ModifiedDate],            
                  --  SC.[CompanyID],            
     [IsRightToRepresentReceived],            
     [IsRightToRepresentSent],            
     IsAuthorizeText,      
     SC.SummaryNotes,            
     IsBestNumberToReach,            
     BestTimeToReach,            
     IsEmailCorrect,            
     IsRequestForReference as IsRequestReference,            
     RemotePosition,            
     RelocationPosition as ReLocationPosition,            
     ThoughtsAboutRole,            
     AccomplishmentOfSkill,            
     IntiativesInrole,            
     ReasonToWorkWithClient,            
     CompanyMissionAppeal,    
  CPD.IsMobile, --added by chaitali    
  CPD.IsHome,    
  CPD.IsWork,    
  CPD.IsEmail,    
  CPD.AlternateNumber,    
  CPD.AlternativeEmail,  
  CPD.SelectedAdditionalEmails  
  
                  FROM [dbo].SubmissionConfirmationChecklistTxn SC WITH (NOLOCK)            
                  LEFT JOIN [dbo].[EducationVerificationDtlAtSubmissionChkl] Edu WITH (NOLOCK) ON SC.SubmissionConfirmationChecklistTxnID = Edu.SubmissionConfirmationChecklistTxnID            
                  LEFT JOIN [dbo].[InterviewDtlAtSubmissionChkl] Inv WITH (NOLOCK) ON SC.SubmissionConfirmationChecklistTxnID = Inv.SubmissionConfirmationChecklistTxnID            
                  LEFT JOIN [dbo].[JobChangeDtlAtSubmissionChkl] JC WITH (NOLOCK) ON SC.SubmissionConfirmationChecklistTxnID = JC.SubmissionConfirmationChecklistTxnID            
                  LEFT JOIN [dbo].[BenefitsDtlAtSubmissionChkl] BNF WITH (NOLOCK) ON SC.SubmissionConfirmationChecklistTxnID = BNF.SubmissionConfirmationChecklistTxnID            
                  LEFT JOIN [dbo].[SponsershipDtlAtSubmissionChkl] SPN WITH (NOLOCK) ON SC.SubmissionConfirmationChecklistTxnID = SPN.SubmissionConfirmationChecklistTxnID            
                  LEFT JOIN [dbo].[WorkedforClientDtlAtSubmissionChkl] WFC WITH (NOLOCK) ON SC.SubmissionConfirmationChecklistTxnID = WFC.SubmissionConfirmationChecklistTxnID            
                  LEFT JOIN [dbo].[Selection] S WITH (NOLOCK) ON SC.SelectionID=S.SelectionID            
                  LEFT JOIN [dbo].[CandidateVisa] CV WITH (NOLOCK) ON CV.CandidateID=S.CandidateID            
                  LEFT JOIN [dbo].CandidateMaster CM WITH (NOLOCK) ON S.CandidateID=CM.CandidateID     
               LEFT JOIN [dbo].[ContactPreferenceDtlAtSubmissionChkl] CPD WITH (NOLOCK) ON SC.SubmissionConfirmationChecklistTxnID = CPD.SubmissionConfirmationChecklistTxnID            
    
             WHERE SC.SelectionID = @SelectionID;            
            
             SELECT  DISTINCT             
    SkillGridID,            
                    Skill AS SkillName,            
                    SkillDuration AS DurationUsed,            
                    SkillUsed AS WaySkillUsed            
            
             FROM SkillGridTxn GN WITH (NOLOCK)            
                  LEFT JOIN SubmissionConfirmationChecklistTxn SCTxn WITH (NOLOCK) ON GN.SubmissionConfirmationChecklistTxnID = SCTxn.SubmissionConfirmationChecklistTxnID            
             WHERE SCTxn.SelectionID = @SelectionID;            
            
             SELECT GapNotes AS GapText,            
                    GapNotesID            
             FROM GapNotesTxn GN WITH (NOLOCK)            
                  LEFT JOIN SubmissionConfirmationChecklistTxn SCTxn WITH (NOLOCK) ON GN.SubmissionConfirmationChecklistTxnID = SCTxn.SubmissionConfirmationChecklistTxnID            
             WHERE SCTxn.SelectionID = @SelectionID;            
  --END            
  --ELSE            
  --BEGIN            
  -- SELECT TOP 1 0 as SubmissionConfirmationChecklistTxnID,            
  --                  SC.[SelectionID],            
  --                  [IsEachPositionDiscussed],            
  --                  [IsDateOfEmployementVerified],            
  --                  [IsEmployersVerified],            
  --                  [IsEducationVerified] AS IseducationVerified,            
  --                  HighestDegreeID AS HighestDegree,            
  --                  [HaveCopyOfHighestDegree],            
  --                  [ReasonForChange] AS ChangeReason,            
  --                  [ReasonForChangeText],            
  --                  [IsLookingForChangeLong],       
  --                  [LookingForChangeNotes],            
  --                  [HaveYouBeenInterviewing],            
  --                  [InterviewJobType],            
  --                  [IsExpectingOfferSoon],            
  --                  [OfferJobType],            
  --                  [InterviewedInLast3Month],            
  --                  Inv.JobTypeID AS [InterviewedInLast3MonthForType],            
  --                  [InterviewForPostion],            
  --                  [IsInterviewWithClient],            
  --                  [InterviewResult],            
  --                  [InterviewResultText],           
  --                  [HaveWorkedFortheclient],            
  --                  WFC.JobTypeID AS [WorkedForType],            
  --                  [ManagerName],            
  --                  [AnyRestriction],            
  --                  [AnyRestrictionText],            
  --       [Birthdate],            
  --                  [PartialSSN],            
  --                  [IsReadyToDriveDistance],            
  --                  [PlanToCommute],            
  --                  [UnderstandContractPostion],            
  --                  [RateResponse],            
  --                  [RateResponseText],            
  --                  [IntrestedInHealthBenefit],            
  --                  [IntrestedDentalBenefit],            
  --                  [Intrested401kBenefit],            
  --                  [VoluntraryBenefits] AS Voluntarybenefits,            
  --                  [InterviewNotice],            
  --                  [InterviewNoticeText],            
  --                  [TimeToStartText],            
  --                  [IsSponsorshipRequired],            
  --                  [VisaStatus],            
  --                  [SponsorshipExpireDate],            
  --                  [IsAuthorizeToWorkInUs],            
  --                  [CreatedBy],            
  --                  [CreateDate],            
  --                  [ModifiedBy],            
  --                  [ModifiedDate],            
  --                  SC.[CompanyID],            
  --   [IsRightToRepresentReceived],            
  --   [IsRightToRepresentSent]            
            
  --    FROM SubmissionConfirmationChecklistTxn SC            
  --    LEFT JOIN [dbo].[EducationVerificationDtlAtSubmissionChkl] Edu WITH (NOLOCK) ON SC.SubmissionConfirmationChecklistTxnID = Edu.SubmissionConfirmationChecklistTxnID            
  --                LEFT JOIN [dbo].[InterviewDtlAtSubmissionChkl] Inv WITH (NOLOCK) ON SC.SubmissionConfirmationChecklistTxnID = Inv.SubmissionConfirmationChecklistTxnID            
  --                LEFT JOIN [dbo].[JobChangeDtlAtSubmissionChkl] JC WITH (NOLOCK) ON SC.SubmissionConfirmationChecklistTxnID = JC.SubmissionConfirmationChecklistTxnID            
  --                LEFT JOIN [dbo].[BenefitsDtlAtSubmissionChkl] BNF WITH (NOLOCK) ON SC.SubmissionConfirmationChecklistTxnID = BNF.SubmissionConfirmationChecklistTxnID            
  --                LEFT JOIN [dbo].[SponsershipDtlAtSubmissionChkl] SPN WITH (NOLOCK) ON SC.SubmissionConfirmationChecklistTxnID = SPN.SubmissionConfirmationChecklistTxnID            
  --                LEFT JOIN [dbo].[WorkedforClientDtlAtSubmissionChkl] WFC WITH (NOLOCK) ON SC.SubmissionConfirmationChecklistTxnID = WFC.SubmissionConfirmationChecklistTxnID            
  --    LEFT JOIN Selection S on SC.SelectionID=S.SelectionID            
  -- WHERE S.CandidateID=(SELECT CandidateID from Selection S WITH(NOLOCK) WHERE S.SelectionID=@SelectionID)            
  -- ORDER BY SC.SubmissionConfirmationChecklistTxnID DESC            
            
  -- SELECT NULL            
            
  -- SELECT GapNotes AS GapText,            
  --                  GapNotesID            
  --           FROM GapNotesTxn GN            
  --                LEFT JOIN SubmissionConfirmationChecklistTxn SCTxn ON GN.SubmissionConfirmationChecklistTxnID = SCTxn.SubmissionConfirmationChecklistTxnID            
  --   WHERE SCTxn.SelectionID=(SELECT TOP 1 Sctxn.SelectionID FROM SubmissionConfirmationChecklistTxn Sctxn WITH(NOLOCK)            
  --          JOIN Selection S on Sctxn.SelectionID=S.SelectionID            
  --          WHERE S.CandidateID=(SELECT CandidateID FROM Selection S WITH(NOLOCK) WHERE S.SelectionID=@SelectionID)            
  --          ORDER BY SubmissionConfirmationChecklistTxnID DESC)            
  --END            
             SET NOCOUNT OFF;            
         END TRY            
         BEGIN CATCH            
             EXEC uspErrorHandling;            
         END CATCH;            
     END;

GO

