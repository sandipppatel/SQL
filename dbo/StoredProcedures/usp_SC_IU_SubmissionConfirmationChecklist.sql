


CREATE PROCEDURE [usp_SC_IU_SubmissionConfirmationChecklist] 
--	Author		: Haresh Kyada
--	CreatedOn	: 30 AUG 2022
--	Description	: Insert/Update the submission confirmation checklist details(Recruitment level checklist)				
-- =============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       05 oct 2023    Ai module Skill detail Prority level    Added A loop and calling a SP to update Priority level in SkillDetailPriorityLevelTable 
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
,@SummaryNotes VARCHAR(200) = ''
,@IsBestNumberToReach BIT=0
,@BestTimeToReach VARCHAR(200)=''
,@IsEmailCorrect BIT=0
,@IsRequestForReference BIT=0
,@RemotePosition BIT=0
,@RelocationPosition BIT=0
,@ResumeID INT = 0 --ResumeID from CandidateResume Table 
,@SkillsID INT = 0 --SkillsID from ResumeSkills Table
,@IsVerifiedGapInEmployment BIT=NULL
,@IsCommunicationByEmail BIT=NULL
,@IsCommunicationByPhone BIT=NULL
,@IsCommunicationBySMS BIT=NULL
,@VeteranDisclosureID INT=0
,@VeteranStatusID INT=0
,@DisabilityID INT=0
,@SupportContactName VARCHAR(50)=NULL
,@SupportContactPhone VARCHAR(20)=NULL
,@Relationship VARCHAR(50)=NULL
,@SupportContactEmail VARCHAR(255)=NULL
,@IsAuthorizeToDiscuss BIT =1
,@UserID INT=0
,@CompanyID TINYINT=0
,@CandidateSkills TT_SC_CandidateSkillsType READONLY
,@Skills TT_SC_CheckListSkillGridType READONLY
,@GapNotes TT_SC_GapNotesType READONLY

AS
BEGIN
	BEGIN TRY
				
		SET NOCOUNT ON

		DECLARE @ID INT=0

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
					   ,IsVerifiedGapInEmployment
					   ,IsCommunicationByEmail
					   ,IsCommunicationByPhone
					   ,IsCommunicationBySMS)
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
					 ,@IsVerifiedGapInEmployment
					 ,@IsCommunicationByEmail
					 ,@IsCommunicationByPhone
					 ,@IsCommunicationBySMS)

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
						VALUES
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
						VALUES(@ID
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
						VALUES(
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
						VALUES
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
						VALUES(@ID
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
						VALUES(@ID,
							@HaveWorkedFortheclient
							,@WorkedForType
							,@ManagerName
							,@AnyRestriction
							,@AnyRestrictionText
							,@CompanyID)
					
					--Veteran Disclosure At Submission Checklist
						INSERT INTO VeteranDisclosureAtSubmissionChecklist
							(SubmissionConfirmationChecklistTxnID
							,VeteranDisclosureID
							,VeteranStatusID
							,CompanyID)
						VALUES(@ID
							,@VeteranDisclosureID
							,@VeteranStatusID
							,@CompanyID)

					--Voluntary Disclosure At Submission Checklist
						INSERT INTO VoluntaryDisclosureAtSubmissionChecklist
							(SubmissionConfirmationChecklistTxnID
							,DisabilityID
							,SupportContactName
							,SupportContactPhone
							,Relationship
							,SupportContactEmail
							,IsAuthorizeToDiscuss
							,CompanyID)
						VALUES(@ID
							,@DisabilityID
							,@SupportContactName
							,@SupportContactPhone
							,@Relationship
							,@SupportContactEmail
							,@IsAuthorizeToDiscuss
							,@CompanyID)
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
					,IsVerifiedGapInEmployment=@IsVerifiedGapInEmployment
					,IsCommunicationByEmail=@IsCommunicationByEmail
					,IsCommunicationByPhone=@IsCommunicationByPhone
					,IsCommunicationBySMS=@IsCommunicationBySMS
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

			--Veteran Disclosure At Submission Checklist
				UPDATE VeteranDisclosureAtSubmissionChecklist
					SET
						VeteranDisclosureID=@VeteranDisclosureID
						,VeteranStatusID=@VeteranStatusID
					WHERE SubmissionConfirmationChecklistTxnID=@ChecklistTxnID
						AND CompanyID=@CompanyID

			--Voluntary Disclosure At Submission Checklist
				UPDATE VoluntaryDisclosureAtSubmissionChecklist
					SET 
						DisabilityID=@DisabilityID
						,SupportContactName=@SupportContactName
						,SupportContactPhone=@SupportContactPhone
						,Relationship=@Relationship
						,SupportContactEmail=@SupportContactEmail
						,IsAuthorizeToDiscuss=@IsAuthorizeToDiscuss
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
			END
		   
		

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
			END

		IF (@ResumeID <> 0 AND (SELECT Count(1) FROM @CandidateSkills)>0)
		BEGIN

			------Skills------------------------------------------------------------------

			   DECLARE @count INT =0,
					   @Counter INT =0,
					   @SkillDetailID INT =0,
     				   @PriorityLevel INT  =0
     				   --@UserID INT         = 2600

			IF (SELECT Count(1) FROM @Skills)>0
			 BEGIN
								SELECT @SkillsID= SkillsID FROM ResumeSkills WITH (NOLOCK) WHERE ResumeID=@ResumeID
								IF(@SkillsID=0)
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


				--	  IF OBJECT_ID(N'tempdb..#TempSkillDetails') IS NOT NULL
				--		  DROP TABLE #TempSkillDetails 
				--				   CREATE TABLE #TempSkillDetails 
				--				   (
				--				   ID INT IDENTITY (1,1),
				--				   [SkillDetailID] [int] NULL,
				--				   [SkillID] [int] NULL,
				--				   [SkillLevelID] [int] NULL,
				--				   [LastUsed] [int] NULL,
				--				   [YearsUsed] [numeric](5, 2) NULL
				--				   )

				--	  INSERT INTO  #TempSkillDetails
				--	  SELECT * FROM @CandidateSkills WHERE SkillDetailID <> 0  AND SkillDetailID IS NOT NULL
				--						AND SkillDetailID In (SELECT SkillDetailID from SkillDetail where SkillDetailID In (select SkillDetailID from @CandidateSkills))
				--						AND (SkillID IS NOT NULL OR SkillID<>0)

				--   SET @count =(select count(*) from  #TempSkillDetails)
				--   SET @Counter=1

				--WHILE ( @Counter <=@count )
				--	   BEGIN
				--				  SELECT @SkillDetailID=[SkillDetailID]
				--					 FROM #TempSkillDetails
				--					  WHERE ID=@Counter
                      
    --     						SET @PriorityLevel =(SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK) 
    --     								WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))

    --     							IF(@SkillDetailID <> 0)
    --     							BEGIN
    --     								EXEC USP_AI_IU_SkillDetailPriorityLevel @SkillDetailID, @PriorityLevel, 2600
    --     							END
				--	 SET @Counter=@Counter+1
         
				--	 END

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
                    								EXEC USP_AI_IU_SkillDetailPriorityLevel @SkillDetailID, @PriorityLevel, 2600
                    							END

								SET @Counter=@Counter+1   
	    
					 END
			END
			END
END
					--End of Skill

		SELECT @ID  

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

