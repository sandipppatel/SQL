CREATE PROCEDURE [dbo].[Beta_usp_IU_SubmissionConfirmationChecklist]         
-- Author  : Sweta Rana        
-- CreatedOn : 13-6-2019        
-- Description : Insert/Update the submission confirmation checklist details(Recruitment level checklist)        
-- =============================================        
--Change History        
--Sr,No         Name               Date              CAB ID/Reason                       Changes         
-- 1)         Sunil Jadhav       22 oct 2023    Ai module Skill detail Prority level    Added A loop and calling a SP to update Priority level in SkillDetailPriorityLevelTable         
-- 2)   Sweta Rana    7 Nov2023  CAB 10013 - added 5 new fields for Insert and Update in SubmissionConfirmationChecklistTxn table        
-- 3)   Kruti tur    30-Nov-2023 Edited WaySkillUsed for candidate detail & submission check list page - 10013    
--4)   chaitali shinde  1/1/2025  added insert/update in table ContactPreferenceDtlAtSubmissionChkl  
-- =============================================            
  @ChecklistTxnID INT=0        
    ,@SelectionID INT = 0        
           ,@RequirementID INT = 0        
           ,@CandidateID INT = 0        
           ,@IsEachPositionDiscussed BIT = 0        
           ,@IsDateOfEmployementVerified BIT = 0        
           ,@IsEmployersVerified BIT = 0        
           ,@IsEducationVerified BIT = 0        
           ,@HighestDegreeEarned INT =0         
           ,@HaveCopyOfHighestDegree BIT = 0        
           ,@ReasonForChange INT=0        
      ,@ReasonForChangeText varchar(200) = ''        
           ,@IsLookingForChangeLong BIT = 0        
           ,@LookingForChangeNotes VARCHAR(200) =''        
           ,@HaveYouBeenInterviewing BIT = 0        
           ,@InterviewJobType INT=0        
           ,@IsExpectingOfferSoon BIT = 0        
           ,@OfferJobType INT=0        
           ,@InterviewedInLast3Month BIT = 0        
           ,@InterviewedInLast3MonthForType INT=0        
           ,@InterviewForPostion Varchar(200) = ''        
           ,@IsInterviewWithClient BIT = 0        
           ,@InterviewResult INT=0        
           ,@InterviewResultText Varchar(200) =''        
           ,@HaveWorkedFortheclient BIT = 0        
           ,@WorkedForType INT=0        
           ,@ManagerName Varchar(200) = ''        
           ,@AnyRestriction INT=0        
           ,@AnyRestrictionText Varchar(200) = ''        
           ,@Birthdate VARCHAR(50)        
           ,@PartialSSN VARCHAR(50)        
           ,@IsReadyToDriveDistance BIT = 0        
           ,@PlanToCommute INT=0        
           ,@UnderstandContractPostion BIT = 0        
           ,@RateResponse INT=0        
           ,@RateResponseText VARCHAR(200)        
           ,@IntrestedInHealthBenefit BIT = 0        
           ,@IntrestedDentalBenefit BIT = 0        
           ,@Intrested401kBenefit BIT = 0        
           ,@VoluntraryBenefits INT=0        
           ,@InterviewNotice BIT = 0        
           ,@InterviewNoticeText VARCHAR(200) = ''        
           ,@TimeToStartText VARCHAR(200) = ''        
           ,@IsSponsorshipRequired BIT = 0        
           ,@VisaStatus INT=0        
           ,@SponsorshipExpireDate DATETIME        
           ,@IsAuthorizeToWorkInUs BIT = 0        
     ,@IsAuthorizeToWorkInUsText VARCHAR(200) = ''        
     ,@IsRightToRepresentSent BIT=0        
     ,@IsRightToRepresentReceived BIT=0        
     ,@UserID INT=0        
     ,@CompanyID TINYINT=0        
     ,@SummaryNotes VARCHAR(200) = ''        
     ,@IsBestNumberToReach BIT=0        
     ,@BestTimeToReach VARCHAR(200)=''        
     ,@IsEmailCorrect BIT=0        
     ,@IsRequestForReference BIT=0        
     ,@RemotePosition BIT=0        
     ,@RelocationPosition BIT=0        
     ,@ResumeID INT = 0        
      ,@SkillsID INT = 0        
   ,@ThoughtsAboutRole VARCHAR(500)        
   ,@AccomplishmentOfSkill VARCHAR(500)        
   ,@IntiativesInrole VARCHAR(500)        
   ,@ReasonToWorkWithClient VARCHAR(500)        
   ,@CompanyMissionAppeal VARCHAR(500)        
   ,@CandidateWaySkills  SkillDetailWaySkillUsedType READONLY        
   ,@CandidateSkills CandidateSkillsType READONLY        
    ,@Skills Beta_CheckListSkillGridType READONLY        
    ,@GapNotes Beta_GapNotesType READONLY        
    ,@IsMobile BIT = 0,  --- added by chaitali    
    @IsHome BIT = 0,    
    @IsWork BIT = 0,    
    @IsEmail BIT = 0,    
    @AlternateNumber VARCHAR(15) = NULL,    
    @AlternativeEmail VARCHAR(255) = NULL,  
 @SelectedAdditionalEmails VARCHAR(255) = NULL  
AS        
BEGIN        
 BEGIN TRY        
            
  SET NOCOUNT ON        
        
  DECLARE @ID INT=0        
  BEGIN        
          
 IF @ChecklistTxnID=0        
   BEGIN        
    SELECT @ChecklistTxnID=SubmissionConfirmationChecklistTxnID         
     FROM SubmissionConfirmationChecklistTxn WITH(NOLOCK)         
     WHERE SelectionID=@SelectionID AND CompanyID=@CompanyID        
   END        
  IF(@ChecklistTxnID=0 AND NOT EXISTS(SELECT 1 FROM SubmissionConfirmationChecklistTxn WITH(NOLOCK) WHERE SelectionID=@SelectionID  AND CompanyID=@CompanyID ))        
  BEGIN        
        
   INSERT INTO SubmissionConfirmationChecklistTxn        
           (SelectionID        
           ,IsEachPositionDiscussed        
           ,IsDateOfEmployementVerified        
           ,IsEmployersVerified        
           ,Birthdate        
           ,PartialSSN        
           ,IsReadyToDriveDistance        
           ,PlanToCommute        
           ,UnderstandContractPostion        
           ,RateResponse        
           ,RateResponseText        
           ,InterviewNotice        
           ,InterviewNoticeText        
           ,TimeToStartText        
           ,IsRightToRepresentSent        
           ,IsRightToRepresentReceived        
           ,CreatedBy        
           ,CreateDate        
           ,CompanyID        
     ,SummaryNotes        
     ,IsBestNumberToReach        
     ,BestTimeToReach        
     ,IsEmailCorrect        
     ,IsRequestForReference        
     ,RemotePosition        
     ,RelocationPosition        
     ,ThoughtsAboutRole        
     ,AccomplishmentOfSkill        
     ,IntiativesInrole        
     ,ReasonToWorkWithClient        
     ,CompanyMissionAppeal)        
    VALUES        
    (@SelectionID        
    ,@IsEachPositionDiscussed        
    ,@IsDateOfEmployementVerified        
    ,@IsEmployersVerified        
    ,@Birthdate        
    ,@PartialSSN        
    ,@IsReadyToDriveDistance        
    ,@PlanToCommute        
    ,@UnderstandContractPostion        
    ,@RateResponse        
    ,@RateResponseText        
    ,@InterviewNotice        
    ,@InterviewNoticeText        
    ,@TimeToStartText        
    ,@IsRightToRepresentSent        
    ,@IsRightToRepresentReceived        
    ,@UserID        
    ,GETDATE()        
    ,@CompanyID        
    ,@SummaryNotes        
    ,@IsBestNumberToReach        
    ,@BestTimeToReach        
    ,@IsEmailCorrect        
    ,@IsRequestForReference        
    ,@RemotePosition        
    ,@RelocationPosition        
    ,@ThoughtsAboutRole        
    ,@AccomplishmentOfSkill        
       ,@IntiativesInrole        
       ,@ReasonToWorkWithClient        
       ,@CompanyMissionAppeal)        
        
   SET @ID=IDENT_CURRENT('SubmissionConfirmationChecklistTxn')        
        
     IF(@ID>0 )        
     BEGIN        
        
     --Skill Grid        
      INSERT INTO SkillGridTxn        
      (SubmissionConfirmationChecklistTxnID        
      ,Skill        
      ,SkillDuration        
      ,SkillUsed        
      ,CompanyID)        
      SELECT         
      SubmissionConfirmationChecklistTxnID=@ID        
      ,SkillName        
      ,DurationUsed        
      ,SkillUsed        
      ,CompanyID=@CompanyID        
      FROM @Skills        
           
    --Gap Notes        
    INSERT INTO GapNotesTxn        
    (SubmissionConfirmationChecklistTxnID        
    ,GapNotes        
    ,CreatedDate        
    ,UserID        
    ,CompanyID)        
    SELECT SubmissionConfirmationChecklistTxnID=@ID        
    ,GapNotes        
    ,GETDATE()        
    ,UserID=@UserID        
    ,CompanyID=@CompanyID        
    FROM @GapNotes        
        
        
     --Benefits         
      INSERT INTO BenefitsDtlAtSubmissionChkl        
      (SubmissionConfirmationChecklistTxnID        
      ,IntrestedInHealthBenefit        
      ,IntrestedDentalBenefit        
      ,Intrested401kBenefit        
      ,VoluntraryBenefits        
      ,CompanyID)        
    Values        
      (@ID        
  ,@IntrestedInHealthBenefit        
      ,@IntrestedDentalBenefit        
      ,@Intrested401kBenefit        
      ,@VoluntraryBenefits        
      ,@CompanyID)        
        
      --Education Details        
      INSERT INTO EducationVerificationDtlAtSubmissionChkl        
        (SubmissionConfirmationChecklistTxnID         
      ,IsEducationVerified        
      ,HighestDegreeID        
      ,HaveCopyOfHighestDegree        
      ,CompanyID)        
        
      Values(@ID        
      ,@IsEducationVerified        
      ,@HighestDegreeEarned        
      ,@HaveCopyOfHighestDegree        
      ,@CompanyID)        
        
      --InterviewDetails        
      INSERT INTO [dbo].[InterviewDtlAtSubmissionChkl]        
      (SubmissionConfirmationChecklistTxnID        
      ,InterviewedInLast3Month        
      ,JobTypeID        
      ,InterviewForPostion        
      ,IsInterviewWithClient        
      ,InterviewResult        
      ,InterviewResultText        
      ,CompanyID)        
      Values(        
        @ID        
      ,@InterviewedInLast3Month        
      ,@InterviewedInLast3MonthForType        
      ,@InterviewForPostion        
      ,@IsInterviewWithClient        
      ,@InterviewResult        
      ,@InterviewResultText        
      ,@CompanyID)        
        
      --Job Change        
      INSERT INTO JobChangeDtlAtSubmissionChkl        
      (SubmissionConfirmationChecklistTxnID        
      ,ReasonForChange        
      ,ReasonForChangeText        
      ,IsLookingForChangeLong        
      ,LookingForChangeNotes        
      ,HaveYouBeenInterviewing        
      ,InterviewJobType        
      ,IsExpectingOfferSoon        
      ,OfferJobType        
      ,CompanyID)        
    Values        
      (@ID        
      ,@ReasonForChange        
      ,@ReasonForChangeText        
      ,@IsLookingForChangeLong        
      ,@LookingForChangeNotes        
      ,@HaveYouBeenInterviewing        
      ,@InterviewJobType        
      ,@IsExpectingOfferSoon        
      ,@OfferJobType        
      ,@CompanyID)        
        
      --Sponsership        
      INSERT INTO SponsershipDtlAtSubmissionChkl        
      (SubmissionConfirmationChecklistTxnID        
      ,IsSponsorshipRequired        
      ,VisaStatus        
      ,SponsorshipExpireDate        
      ,IsAuthorizeToWorkInUs        
      ,IsAuthorizeText        
      ,CompanyID)        
    Values        
        (@ID        
        ,@IsSponsorshipRequired        
        ,@VisaStatus        
        ,@SponsorshipExpireDate        
        ,@IsAuthorizeToWorkInUs        
     ,@IsAuthorizeToWorkInUsText        
        ,@CompanyID)        
            
    --WorkedForClient        
    INSERT INTO WorkedforClientDtlAtSubmissionChkl        
      (SubmissionConfirmationChecklistTxnID        
      ,HaveWorkedFortheclient        
      ,JobTypeID        
      ,ManagerName        
      ,AnyRestriction        
      ,AnyRestrictionText        
      ,CompanyID)        
        Values        
      (@ID,        
      @HaveWorkedFortheclient        
      ,@WorkedForType        
      ,@ManagerName        
      ,@AnyRestriction        
      ,@AnyRestrictionText        
      ,@CompanyID)        
           
    ---ContactPreferenceDtl    
    INSERT INTO ContactPreferenceDtlAtSubmissionChkl    
      (    
        SubmissionConfirmationChecklistTxnID,    
        IsMobile,    
        IsHome,    
        IsWork,    
        IsEmail,    
        AlternateNumber,            AlternativeEmail,    
        CompanyID,  
  SelectedAdditionalEmails    
      )    
     VALUES    
     (    
        @ID,    
        @IsMobile,    
        @IsHome,    
        @IsWork,    
        @IsEmail,    
        @AlternateNumber,    
        @AlternativeEmail,    
        @CompanyID,  
  @SelectedAdditionalEmails   
     )    
    
            
   END        
     END        
  ELSE        
  BEGIN        
  --SubmissionConfirmationChecklistTxn        
   UPDATE [dbo].[SubmissionConfirmationChecklistTxn]        
   SET         
      IsEachPositionDiscussed = @IsEachPositionDiscussed        
     ,IsDateOfEmployementVerified = @IsDateOfEmployementVerified        
     ,IsEmployersVerified = @IsEmployersVerified        
     ,Birthdate = @Birthdate        
     ,PartialSSN = @PartialSSN        
     ,IsReadyToDriveDistance = @IsReadyToDriveDistance        
     ,PlanToCommute = @PlanToCommute        
     ,UnderstandContractPostion = @UnderstandContractPostion        
     ,RateResponse = @RateResponse        
     ,RateResponseText= @RateResponseText        
     ,InterviewNotice = @InterviewNotice        
     ,InterviewNoticeText = @InterviewNoticeText        
     ,TimeToStartText = @TimeToStartText        
     ,IsRightToRepresentSent= @IsRightToRepresentSent        
     ,IsRightToRepresentReceived = @IsRightToRepresentReceived        
     ,ModifiedBy = @UserID        
     ,ModifiedDate = GETDATE()        
     ,SummaryNotes=@SummaryNotes         
     ,IsBestNumberToReach=@IsBestNumberToReach        
     ,BestTimeToReach=@BestTimeToReach        
     ,IsEmailCorrect=@IsEmailCorrect        
     ,IsRequestForReference=@IsRequestForReference        
     ,RemotePosition=@RemotePosition        
     ,RelocationPosition=@RelocationPosition        
     ,ThoughtsAboutRole=@ThoughtsAboutRole        
     ,AccomplishmentOfSkill=@AccomplishmentOfSkill        
     ,IntiativesInrole=@IntiativesInrole        
     ,ReasonToWorkWithClient=@ReasonToWorkWithClient        
     ,CompanyMissionAppeal=@CompanyMissionAppeal        
        
        
   WHERE SubmissionConfirmationChecklistTxnID=@ChecklistTxnID        
    AND SelectionID=@SelectionID        
    AND CompanyID=@CompanyID        
        
   SET @ID = @ChecklistTxnID        
        
   --Benefits        
   UPDATE [dbo].[BenefitsDtlAtSubmissionChkl]        
   SET         
     IntrestedInHealthBenefit = @IntrestedInHealthBenefit        
     ,IntrestedDentalBenefit = @IntrestedDentalBenefit        
     ,Intrested401kBenefit = @Intrested401kBenefit        
     ,VoluntraryBenefits = @VoluntraryBenefits            
      WHERE SubmissionConfirmationChecklistTxnID=@ChecklistTxnID        
   AND CompanyID=@CompanyID        
        
   --Education Verification        
   UPDATE [dbo].[EducationVerificationDtlAtSubmissionChkl]        
   SET         
         IsEducationVerified =@IsEducationVerified        
      ,HighestDegreeID = @HighestDegreeEarned        
      ,HaveCopyOfHighestDegree = @HaveCopyOfHighestDegree         
   WHERE SubmissionConfirmationChecklistTxnID=@ChecklistTxnID        
   AND CompanyID=@CompanyID        
        
   --Interview Details        
   UPDATE [dbo].[InterviewDtlAtSubmissionChkl]        
     SET         
      InterviewedInLast3Month = @InterviewedInLast3Month        
     ,JobTypeID = @InterviewedInLast3MonthForType        
     ,InterviewForPostion =@InterviewForPostion        
     ,IsInterviewWithClient = @IsInterviewWithClient        
     ,InterviewResult = @InterviewResult        
     ,InterviewResultText = InterviewResultText        
    WHERE SubmissionConfirmationChecklistTxnID=@ChecklistTxnID        
    AND CompanyID=@CompanyID        
        
    --Job Change        
    UPDATE [dbo].[JobChangeDtlAtSubmissionChkl]        
    SET         
       ReasonForChange = @ReasonForChange        
      ,ReasonForChangeText = @ReasonForChangeText        
      ,IsLookingForChangeLong = @IsLookingForChangeLong        
      ,LookingForChangeNotes = @LookingForChangeNotes        
      ,HaveYouBeenInterviewing = @HaveYouBeenInterviewing        
      ,InterviewJobType = @InterviewJobType        
      ,IsExpectingOfferSoon = @IsExpectingOfferSoon        
      ,OfferJobType = @OfferJobType        
    WHERE SubmissionConfirmationChecklistTxnID=@ChecklistTxnID        
    AND CompanyID=@CompanyID        
        
    --Sponsarship        
    UPDATE [dbo].[SponsershipDtlAtSubmissionChkl]        
      SET         
       IsSponsorshipRequired = @IsSponsorshipRequired        
      ,VisaStatus = @VisaStatus        
      ,SponsorshipExpireDate = @SponsorshipExpireDate        
      ,IsAuthorizeToWorkInUs = @IsAuthorizeToWorkInUs        
      ,IsAuthorizeText = @IsAuthorizeToWorkInUsText        
     WHERE SubmissionConfirmationChecklistTxnID=@ChecklistTxnID        
     AND CompanyID=@CompanyID        
        
   UPDATE [dbo].[WorkedforClientDtlAtSubmissionChkl]        
      SET         
       HaveWorkedFortheclient = @HaveWorkedFortheclient        
      ,JobTypeID = @WorkedForType        
      ,ManagerName = @ManagerName        
      ,AnyRestriction = @AnyRestriction     
      ,AnyRestrictionText = @AnyRestrictionText        
    WHERE SubmissionConfirmationChecklistTxnID=@ChecklistTxnID        
     AND CompanyID=@CompanyID        
        
   --Skill Grid        
   DELETE FROM SkillGridTxn WHERE SubmissionConfirmationChecklistTxnID=@ChecklistTxnID        
           
   INSERT INTO SkillGridTxn        
      (SubmissionConfirmationChecklistTxnID        
      ,Skill        
      ,SkillDuration        
      ,SkillUsed        
      ,CompanyID)        
      SELECT         
      @ID        
      ,SkillName        
      ,DurationUsed        
      ,SkillUsed        
      ,@CompanyID        
      FROM @Skills        
        
   --Gap Notes        
   DELETE FROM GapNotesTxn WHERE SubmissionConfirmationChecklistTxnID=@ChecklistTxnID        
           
   INSERT INTO GapNotesTxn        
    (SubmissionConfirmationChecklistTxnID        
    ,GapNotes        
    ,CreatedDate        
    ,UserID        
    ,CompanyID)        
    SELECT  @ID        
    ,GapNotes        
    ,GETDATE()        
    ,@UserID        
    ,@CompanyID        
    FROM @GapNotes        
        
 ---ContactPreferenceDtl    
 IF EXISTS (    
    SELECT 1    
    FROM ContactPreferenceDtlAtSubmissionChkl    
    WHERE SubmissionConfirmationChecklistTxnID = @ChecklistTxnID    
)    
BEGIN    
    UPDATE ContactPreferenceDtlAtSubmissionChkl    
    SET    
        IsMobile = @IsMobile,    
        IsHome = @IsHome,    
        IsWork = @IsWork,    
        IsEmail = @IsEmail,    
        AlternateNumber = @AlternateNumber,    
        AlternativeEmail = @AlternativeEmail,  
  SelectedAdditionalEmails = @SelectedAdditionalEmails   
    WHERE SubmissionConfirmationChecklistTxnID = @ChecklistTxnID    
END    
 ---    
            
  END        
             
  END        
        
  --added by Haresh Kyada on 07/11/2019        
  --Update candidate visa status on candidate profile level         
  IF (@CandidateID IS NULL OR @CandidateID=0)        
   BEGIN        
    SELECT @CandidateID=CandidateID FROM Selection WITH(NOLOCK)         
     WHERE SelectionID=@SelectionID        
   END        
  IF (@VisaStatus>0 AND @CandidateID>0)        
   BEGIN        
    IF EXISTS(SELECT 1 FROM CandidateVisa WITH(NOLOCK) WHERE CandidateID=@CandidateID)        
     BEGIN        
      UPDATE  CandidateVisa         
      SET VisaID=@VisaStatus        
       ,VisaExpiryDate=@SponsorshipExpireDate        
       ,VisaNote=@IsAuthorizeToWorkInUsText               
       WHERE CandidateID=@CandidateID AND CompanyID=@CompanyID        
     END        
    ELSE        
     BEGIN        
      INSERT INTO CandidateVisa(VisaID,VisaExpiryDate,CandidateID,VisaNote,CompanyID)        
      VALUES(@VisaStatus,@SponsorshipExpireDate,@CandidateID,@IsAuthorizeToWorkInUsText,@CompanyID)        
     END        
     --EXEC Beta_usp_IU_CandidateVisaLog @VisaStatus,@SponsorshipExpireDate,@IsAuthorizeToWorkInUsText,@CandidateID,@CompanyID,@UserID , 'Sub-Checklist'        
   END        
        
        
   DECLARE @count INT =0,        
           @Counter INT =0,        
           @SkillDetailID INT =0,        
         @PriorityLevel INT  =0,        
         @AIUserID INT         = 2600        
        
IF (SELECT Count(1) FROM @Skills)>0        
 BEGIN        
     SELECT @SkillsID= SkillsID FROM ResumeSkills WITH (NOLOCK) WHERE ResumeID=@ResumeID        
     IF(@SkillsID=0 AND @ResumeID > 0)        
      BEGIN        
       INSERT INTO [dbo].[ResumeSkills](ResumeID,CompanyID )          
        VALUES (@ResumeID,@CompanyID )         
       SET  @SkillsID=IDENT_CURRENT('ResumeSkills')               
      END        
        
 IF Exists (Select 1 from @CandidateSkills  WHERE (SkillDetailID <> 0 OR SkillDetailID IS NOT NULL)  AND (SkillID IS NOT NULL OR SkillID<>0) )        
    BEGIN          
                               
     UPDATE [dbo].SkillDetail        
      SET SkillID = a.SkillID        
       ,[SkillLevelID] = a.SkillLevelID        
       ,[LastUsed]  = a.LastUsed        
       ,[YearsUsed] = a.YearsUsed                   
       FROM @CandidateSkills a        
      WHERE a.SkillDetailID <> 0  AND a.SkillDetailID IS NOT NULL        
       AND a.SkillDetailID = SkillDetail.SkillDetailID        
       AND (a.SkillID IS NOT NULL OR a.SkillID<>0)        
        
               
        
        
        
            
        
        
    --   IF OBJECT_ID(N'tempdb..#TempSkillDetails') IS NOT NULL        
    --    DROP TABLE #TempSkillDetails         
    --       CREATE TABLE #TempSkillDetails         
    --       (        
    --       ID INT IDENTITY (1,1),        
    --       [SkillDetailID] [int] NULL,        
    --       [SkillID] [int] NULL,        
    --       [SkillLevelID] [int] NULL,        
    --       [LastUsed] [int] NULL,        
    --       [YearsUsed] [numeric](5, 2) NULL        
    --       )        
        
    --   INSERT INTO  #TempSkillDetails        
    --   SELECT * FROM @CandidateSkills WHERE SkillDetailID <> 0  AND SkillDetailID IS NOT NULL        
    --      AND SkillDetailID In (SELECT SkillDetailID from SkillDetail where SkillDetailID In (select SkillDetailID from @Skills))        
    --      AND (SkillID IS NOT NULL OR SkillID<>0)        
        
    --   SET @count =(select count(*) from  #TempSkillDetails)        
    --   SET @Counter=1        
        
    --WHILE ( @Counter <=@count )        
    --    BEGIN        
    --      SELECT @SkillDetailID=[SkillDetailID]        
    --      FROM #TempSkillDetails        
    --       WHERE ID=@Counter        
                              
    --           SET @PriorityLevel =(SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK)         
    --             WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))        
        
    --            IF(@SkillDetailID <> 0)        
    --            BEGIN        
    --             EXEC USP_AI_IU_SkillDetailPriorityLevel @SkillDetailID, @PriorityLevel, @AIUserID        
    --            END        
    --  SET @Counter=@Counter+1        
                 
    --  END        
        
END         
   IF Exists (Select 1 from @CandidateSkills  WHERE (SkillDetailID = 0 OR SkillDetailID IS NULL)        
                        AND (SkillID IS NOT NULL OR SkillID<>0)        
                       AND SkillID NOT IN(SELECT SkillID from SkillDetail WHERE SkillsID=@SkillsID) )        
       BEGIN         
        
           DECLARE @OldSkillDetail INT =(SELECT top 1 SkillDetailID FROM [SkillDetail] order by 1 desc)        
        
    INSERT INTO [dbo].[SkillDetail]        
         ([SkillID]        
         ,[SkillLevelID]        
         ,[LastUsed]        
         ,[YearsUsed]        
         ,[SkillsID]        
         ,[CompanyID])        
     SELECT a.SkillID       
       ,a.SkillLevelID        
       ,a.LastUsed        
       ,a.YearsUsed        
       ,@SkillsID        
       ,@CompanyID        
     FROM @CandidateSkills a        
      WHERE (a.SkillDetailID = 0 OR a.SkillDetailID IS NULL)        
       AND (a.SkillID IS NOT NULL OR a.SkillID<>0)        
       AND a.SkillID NOT IN(SELECT SkillID from SkillDetail WHERE SkillsID=@SkillsID)        
        
           DECLARE @NewSkillDetail INT =0        
        
           SET  @NewSkillDetail=IDENT_CURRENT('SkillDetail')        
        
        
        
        
               IF OBJECT_ID(N'tempdb..#TempSkillDetail') IS NOT NULL        
                   DROP TABLE #TempSkillDetail         
                            CREATE TABLE #TempSkillDetail         
                            (        
                            ID INT IDENTITY (1,1),        
                            [SkillDetailID] [int] NULL,        
                         [SkillID] [int] NULL,        
                         [SkillLevelID] [int] NULL,        
                         [LastUsed] [int] NULL,        
                         [YearsUsed] [numeric](5, 2) NULL        
                            )        
                   
                INSERT INTO #TempSkillDetail        
                SELECT SkillDetailID        
               ,SkillID        
             ,SkillLevelID        
                    ,LastUsed        
                    ,YearsUsed        
                FROM SkillDetail WHERE SkillDetailID BETWEEN @OldSkillDetail AND @NewSkillDetail        
        
        
   -------------------------type  Update -------------------------------------         
   DECLARE @CandidateWaySkillsVariable TABLE         
   ([SkillDetailSkillUsedID] [int] NULL,[SkillDetailID] [int] NULL,[SkillID] [int] NULL,[SkillLevelID] [int] NULL,[LastUsed] [int] NULL,[YearsUsed] [numeric](5, 2) NULL,[WaySkillUsed] [varchar](200) NULL)        
          
  INSERT INTO @CandidateWaySkillsVariable         
        SELECT * from @CandidateWaySkills        
        
        
    UPDATE @CandidateWaySkillsVariable        
     SET         
      SkillDetailID = d.SkillDetailID        
     FROM @CandidateWaySkillsVariable t        
     INNER JOIN #TempSkillDetail d ON t.SkillID = d.SkillID        
        
  -------------------------END -------------------------------------         
          
          
          
          
          
                   
      SET @count= (select count(*) from  #TempSkillDetail)        
      SET @Counter=1        
        
        
           WHILE ( @Counter <=@count )        
                      BEGIN                            
                                 SELECT @SkillDetailID=[SkillDetailID]        
                                    FROM #TempSkillDetail        
                                     WHERE ID=@Counter        
                                         
                       SET @PriorityLevel =( SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK)         
                         WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))        
        
        IF @PriorityLevel IS NULL         
          BEGIN         
          SET @PriorityLevel =1        
          END         
                                     
                        IF(@SkillDetailID <> 0)        
                        BEGIN        
                         EXEC USP_AI_IU_SkillDetailPriorityLevel @SkillDetailID, @PriorityLevel, @AIUserID        
                        END        
        
                    SET @Counter=@Counter+1           
             
         END        
END        
        
        
  ---- Update existing records        
     UPDATE SkillDetailWaySkillUsed        
     SET         
      WaySkillUsed = d.WaySkillUsed        
     FROM SkillDetailWaySkillUsed t        
     INNER JOIN @CandidateWaySkills d ON t.SkillDetailID = d.SkillDetailID;        
         
     -- Insert new records        
        
           
  INSERT INTO SkillDetailWaySkillUsed (SkillDetailID, WaySkillUsed)        
     SELECT d.SkillDetailID, WaySkillUsed        
     FROM @CandidateWaySkillsVariable d        
     INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillDetailID=D.SkillDetailID        
     WHERE NOT EXISTS (        
        
      SELECT 1        
      FROM SkillDetailWaySkillUsed SDWSU WITH (NOLOCK)              
      WHERE SDWSU.SkillDetailID = d.SkillDetailID );        
    --------------------Code End By Kunal----------------------------        
        
END        
        
  SELECT @ID          
        
  SET NOCOUNT OFF        
 END TRY        
        
 BEGIN CATCH        
  EXEC uspErrorHandling        
 END CATCH;        
END

GO

