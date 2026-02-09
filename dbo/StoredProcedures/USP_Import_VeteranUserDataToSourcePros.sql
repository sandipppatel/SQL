
CREATE PROCEDURE [USP_Import_VeteranUserDataToSourcePros]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 20-02-2017
	-- Description	: Insert Veteran User to Candidate. When case work has approve the veteran after profile validate, this Approved veteran can make as a candidate in Sourcepros.
	-- =============================================
	-- Add the parameters for the stored procedure here		
	--** Change History
	--**************************
	--** Author			Date			Description (Why this change)
	--	Haresh Kyada	22/05/2017		candidate master update query basic details of vetrans and IsVerifiedByEmial=1
	--==========================================================
		----- SECTION - PERSONAL INFORMATION ------------
		@VeteranUniqueID varchar(250) = NULL
		,@EmailUserMaster varchar(250) = NULL  ----- For CandidateMaster Table
		--,@VeteranUserID int = 0 
		--,@UserID int = 0
        ,@FirstName varchar(50) = ''
        ,@MiddleName varchar(50) = ''
        ,@LastName varchar(50) = ''
        ,@PreferredName varchar(150) = ''
        ,@GenderID int = NULL
        ,@HumanRaceID int = NULL
        ,@ServiceBranchID int = NULL
        ,@PresentStatusID int = NULL 
        ,@ServiceDate varchar(20) = NULL
        ,@ServiceCompletingDate datetime = NULL
        ,@OtherEmail varchar(150) = ''
        ,@CellPhone varchar(25) = ''
        ,@ModifiedBy int = 0
        ,@CareerStartID  int = NULL 
		,@IsApprovedByCaseWorker BIT = 0
		,@Address1 VARCHAR(200) = ''
		,@Address2  VARCHAR(200)= ''
		,@ZIPCode NVARCHAR(15)= 0		
		,@CareerStartDate datetime = NULL
		,@CareerEndDate datetime = NULL
		,@ConvictedID	int=NULL
		,@VeteranServiceMasterID int =NULL
		,@HearAboutVQVeteranServices varchar(150) = NULL
		,@SecurityClearanceID INT=NULL
		,@SecurityClearanceLevelID INT=NULL
		,@SecurityTopSecretID INT=NULL
		,@SecurityStatusClearanceID INT=NULL
		,@StatusActiveORCurrentDate VARCHAR(20)=null
		,@StatusExpiryDate VARCHAR(20)=null

		----- SECTION - MILITARY INFORMATION ------------
		,@MilitaryInstallation varchar(150) = NULL
		,@EASAndETS varchar(150)=null
		,@VeteranUserMilitaryServiceTypeID int = 0
		,@BarriersToEmployment varchar(250) = NULL		
		,@BilletTVP VeteranUserMilitaryServiceBilletType READONLY
		,@SchoolTVP VeteranUserFormalMilitarySchoolType READONLY      
		,@ProfessionalSchoolTVP VeteranUserProfessionalMilitarySchoolType READONLY
		,@CertificatesTVP VeteranUserMilitaryCertificatesType READONLY


		----- SECTION - CIVILIAN EDUCATION ------------
		,@CivilianEducationID	int	= 0
		,@SchoolName	Varchar(150) = NULL
		,@SchoolCompletionDate	Varchar(20) = NULL
		,@HaveAnySpecialtyID int =0
		,@PresentlyEnrolledAnyClassID int =0
		,@ApplyFutureStudyID int=0
		,@DegreeCertificate	Varchar(150) = NULL
		,@AreaOfInterested	Varchar(1000) = NULL
		----PresentStudy
		,@VeteranUserEducationPresentStudyingID INT	= 0
		,@PresentSchoolName Varchar(150) = NULL
		,@PresentCourseWork Varchar(250) = NULL
		,@DoPlanforGraduateID INT = 0
		,@WhenPlanforGraduate Varchar(20) = NULL
		----FutureStudy
		,@VeteranUserEducationFutureStudyID INT	= 0
		,@FutureSchoolName Varchar(150) = NULL
		,@FutureCourseWork Varchar(250) = NULL
		,@ReasonForNeedStudy Varchar(500) = NULL
		,@HavebeenAcceptedIntoSchoolID INT = 0
		,@SpecialtyTvp  VeteranUserEducationSpecialtyType READONLY


		----- SECTION - PAST  CIVILIAN EMPLOYMENT ------------
		,@HadAnyCivilianEmploymentID INT= 0
	
		,@PastCivilianDetailType  VeteranUserPastCivilianEmploymentDetailType READONLY

	
		----- SECTION - PAST CAREER INTEREST ------------
		,@MinCompensation MONEY = NULL
		,@IsFindEmployment BIT = NULL
		,@IsNotWillingToMove BIT = NULL
		,@DistanceWillingToCommute NUMERIC(5,2) = NULL
		,@TimeWillingToCommute VARCHAR(50) = NULL
		,@IsPriorProfileCreated BIT = NULL
		,@MethodToBegunSearch VARCHAR(500) = NULL
		,@IsAnyOfferYouHad BIT = NULL
		,@IsAnyOfTheseOfferAccepted BIT = NULL
		,@ReasonForNotAcceptedOffer VARCHAR(500) = NULL
		,@GreatestStrengths VARCHAR(500) = NULL
		,@GreatestWeaknesses VARCHAR(500) = NULL	
		,@ExampleOfStrengthsDemonstrated VARCHAR(4000) = NULL
		,@ProfessionalAchievements VARCHAR(500) = NULL
		,@QualitiesAndCharacteristicOfEmployer VARCHAR(1500) = NULL
		,@TranslateToCivilianEmployment VARCHAR(1500) = NULL
		,@LongTermCareerGoals VARCHAR(500) = NULL
		,@IsJobOutsideOfTargetAreaPreferrable BIT = NULL
		,@ReasonToRemainInPresentArea VARCHAR(1500) = NULL
		,@IsWillingToWorkOnNonSchedule BIT = NULL
		,@TypeOfWorkSchedule VARCHAR(500) = NULL
		,@IsWillingToTravel BIT = NULL
		,@FrequencyForTravel VARCHAR(500) = NULL
		,@ReasonForOpposedToTravel VARCHAR(500) = NULL
		,@WhenAvailableToBeginWork VARCHAR(500) = NULL
		,@TypeOfEmploymentWillingToFind VARCHAR(4000) = NULL
		,@OrderToAttainThisEmployment VARCHAR(4000) = NULL

		,@VeteranUserCareerInterestJobRequireTvp VeteranUserCareerInterestJobRequireType READONLY
		,@VeteranUserCareerInterestFormOfEmploymentTvp VeteranUserCareerInterestFormOfEmploymentType READONLY
		,@VeteranUserCareerInterestFindEmploymentTvp VeteranUserCareerInterestJobRequireLocationType READONLY
		,@VeteranUserCareerInterestNotWillingToMoveTvp VeteranUserCareerInterestJobRequireLocationType READONLY


		----- SECTION - ADDITIONAL SKILLS------------
		,@IsMemberOfOrg BIT = NULL
		,@IsSpeakAnyForeignLanguages BIT = NULL
		,@VeteranUserAdditionalSkillMemberOfOrgTvp [VeteranUserAdditionalSkillMemberOfOrgType] READONLY
		,@VeteranUserAdditionalSkillDetailTvp VeteranUserAdditionalSkillDetailType READONLY
		,@VeteranUserAdditionalSkillForeignLangTvp VeteranUserAdditionalSkillForeignLangType READONLY
		,@VeteranUserAdditionalAreaOfInterestTvp VeteranUserAdditionalAreaOfInterestType READONLY
		
		----- SECTION - CASE WORKER NOTE------------
		,@ViaquestNotes varchar(max) = NULL
		,@ViaquestSummary varchar(max) = NULL
		,@CaseManagerInterviewDate DateTime=NULL
		,@CandidateInterviewDate DateTime=NULL
		,@CaseManagerFollowUpDate DateTime=NULL
		,@ProfileStatusID  INT=NULL
		----- SECTION - CASE WORKER DETAIL------------
		,@DateOfReferral Datetime  = NULL
		,@CaseWorkerDisplayUserName varchar(25) = NULL
		,@CaseWorkerWorkPhone varchar(25) = NULL
		,@CaseWorkerCellPhoneUserMaster varchar(25) = NULL
		,@CaseWorkerIsActive bit = 1
		,@CaseWorkerExtension varchar(5) = NULL
		,@CaseWorkerLocationID tinyint = 0
		,@CaseWorkerEmailFromUserMaster  varchar(250) = NULL -----------  It takes from UserMaster for case worker.
			
AS
BEGIN
	BEGIN TRY
		---SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
	
		--FIRST INSERT TO VeteranUserMaster TABLE IN SOURCEPROS DB
		DECLARE @VeteranUserID INT  = 0,  @UserID int = 0 

		IF @ConvictedID=0
			set @ConvictedID=null
		IF @ServiceBranchID=0
			set @ServiceBranchID=null
		IF @PresentStatusID=0
			set @PresentStatusID=null
		IF @VeteranUserMilitaryServiceTypeID = 0 
			SET @VeteranUserMilitaryServiceTypeID = NULL
		IF @VeteranServiceMasterID=0
			SET @VeteranServiceMasterID=NULL
		IF @SecurityClearanceID=0
			set @SecurityClearanceID=null

		SET @CellPhone = REPLACE(@CellPhone, '-','')

		Declare @AddressID1 int =0, @AddressID int = 0 

		IF @VeteranUniqueID <> '' AND @VeteranUniqueID IS NOT NULL
		BEGIN

		IF NOT EXISTS(SELECT 1 FROM [dbo].[VeteranUserMaster] WHERE VeteranUniqueID = @VeteranUniqueID )
			BEGIN
				INSERT INTO [dbo].[VeteranUserMaster]
						   ([UserID]
						   ,[FirstName]
						   ,[MiddleName]
						   ,[LastName]
						   ,[PreferredName]
						   ,[GenderID]
						   ,[HumanRaceID]
						   ,[ServiceBranchID]
						   ,[PresentStatusID]
						   ,[ServiceDate]
						   ,[ServiceCompletingDate]
						   ,[OtherEmail]
						   ,[CellPhone]
						   ,[CreatedDate]
						   ,[ModifiedBy]
						   ,[ModifiedDate]
						   ,[CareerStartID]
						   ,[IsApprovedByCaseWorker]
						   ,[ConvictedID]
						   ,[VeteranServiceMasterID]
						   ,[HearAboutVQVeteranServices]
						   ,[VeteranUniqueID]
						   ,[SecurityClearanceID])
				VALUES
						(@UserID  
						   ,@FirstName  
						   ,@MiddleName  
						   ,@LastName  
						   ,@PreferredName  
						   ,@GenderID  
						   ,@HumanRaceID  
						   ,@ServiceBranchID  
						   ,@PresentStatusID  
						   ,@ServiceDate  
						   ,@ServiceCompletingDate 
						   ,@OtherEmail 
						   ,@CellPhone  
						   ,GETDATE()
						   ,NULL
						   ,NULL
						   ,@CareerStartID
						   ,@IsApprovedByCaseWorker
						   ,@ConvictedID 
						   ,@VeteranServiceMasterID
						   ,@HearAboutVQVeteranServices
						   ,@VeteranUniqueID
						   ,@SecurityClearanceID )

				SET @VeteranUserID = IDENT_CURRENT('VeteranUserMaster')
				 

				UPDATE [dbo].[VeteranUserMaster] SET UserID = @VeteranUserID
							WHERE VeteranUniqueID = @VeteranUniqueID AND VeteranUserID =@VeteranUserID

			END
		ELSE
			BEGIN
					UPDATE [dbo].[VeteranUserMaster] 
						SET	  [FirstName] = @FirstName 
							  ,[MiddleName] = @MiddleName 
							  ,[LastName] = @LastName  
							  ,[PreferredName] = @PreferredName  
							  ,[GenderID] = @GenderID 
							  ,[HumanRaceID] = @HumanRaceID 
							  ,[ServiceBranchID] = @ServiceBranchID 
							  ,[PresentStatusID] = @PresentStatusID 
							  ,[ServiceDate] = @ServiceDate 
							  ,[ServiceCompletingDate] = @ServiceCompletingDate 
							  ,[OtherEmail] = @OtherEmail 
							  ,[CellPhone] = @CellPhone 
							  ,[ModifiedDate] = GETDATE() 
							  ,CareerStartID = @CareerStartID
							  ,IsApprovedByCaseWorker = @IsApprovedByCaseWorker
							  ,ConvictedID=@ConvictedID
							  ,VeteranServiceMasterID=@VeteranServiceMasterID
							  ,HearAboutVQVeteranServices = @HearAboutVQVeteranServices
						WHERE VeteranUniqueID = @VeteranUniqueID 

			END
			
			SELECT @UserID = UserID, @VeteranUserID = VeteranUserID FROM [dbo].[VeteranUserMaster] WHERE VeteranUniqueID = @VeteranUniqueID 


				--TABLE VeteranSecurityClearance
				
					IF(@SecurityClearanceID=1)
						BEGIN
							IF @SecurityStatusClearanceID=3
								BEGIN
									SET @StatusActiveORCurrentDate=NULL
								END
							ELSE
								BEGIN
									SET @StatusExpiryDate=NULL
								END
							IF @SecurityClearanceLevelID IS NULL OR @SecurityClearanceLevelID<>3
								BEGIN
									SET @SecurityTopSecretID=NULL
								END
								
							IF (NOT EXISTS (SELECT 1 FROM VeteranSecurityClearance WITH (NOLOCK)
								WHERE UserID =@UserID))
								BEGIN
									INSERT INTO VeteranSecurityClearance
									(UserID
									,SecurityClearanceLevelID
									,SecurityTopSecretID
									,SecurityStatusClearanceID
									,StatusActiveORCurrentDate
									,StatusExpiryDate
									)
									VALUES (@UserID
									,@SecurityClearanceLevelID
									,@SecurityTopSecretID
									,@SecurityStatusClearanceID
									,@StatusActiveORCurrentDate
									,@StatusExpiryDate)
								END
							ELSE
								BEGIN
									UPDATE VeteranSecurityClearance
									SET SecurityClearanceLevelID=@SecurityClearanceLevelID
									,SecurityTopSecretID=@SecurityTopSecretID
									,SecurityStatusClearanceID=@SecurityStatusClearanceID
									,StatusActiveORCurrentDate=@StatusActiveORCurrentDate
									,StatusExpiryDate=@StatusExpiryDate		
									WHERE UserID= @UserID							
								END
						END
					ELSE
						BEGIN
							DELETE FROM VeteranSecurityClearance WHERE 
								UserID=@UserID
						END





			---------- ADDRESS -------------------
			IF (@ZIPCode <> 0 AND @ZIPCode <> '' AND @ZIPCode IS NOT NULL )
				BEGIN
				 
				SET @AddressID1  = ISNULL((Select AddressID from VeteranUserAddress Where VeteranUserID = @VeteranUserID ),0)

					EXEC dbo.usp_IU_AddressMaster 
										@Address1
									,@Address2
									,@ZIPCode
									,0
									,@AddressID1 
									,@AddressID OUTPUT
				 
					IF(@AddressID <> 0 and @VeteranUserID <> 0 AND @AddressID1 = 0
						AND ( NOT EXISTS (SELECT 1
									FROM VeteranUserAddress WITH (NOLOCK)
									WHERE VeteranUserID = @VeteranUserID
									))
								)
						BEGIN
							INSERT INTO [dbo].VeteranUserAddress
								( 
									[AddressID]
									,VeteranUserID
								)  
							VALUES 
								(            
									@AddressID
								,@VeteranUserID
								) 
						END
				END

			DECLARE @VeteranUserMilitaryServiceID INT = 0 , @VeteranUserPastCivilianEmploymentID INT  = 0, @VeteranUserCareerInterestID INT = 0, @VeteranUserAdditionalSkillID INT = 0


			IF @UserID > 0 
				BEGIN 
				------------  SECTION MILITARY SERVICE --------------
					EXEC Usp_Import_IU_VeteranUserMilitaryService
						@UserID=@UserID
						,@VeteranUserMilitaryServiceID=@VeteranUserMilitaryServiceID
						,@MilitaryInstallation=@MilitaryInstallation
						,@VeteranUserMilitaryServiceTypeID=NULL
						,@EASAndETS=@EASAndETS
						,@ServiceToDisabilitiesID=NULL
						,@BarriersToEmployment= NULL

						--,@SecurityClearanceID  = @SecurityClearanceID
						--,@SecurityClearanceLevelID =@SecurityClearanceLevelID
						--,@SecurityTopSecretID =@SecurityTopSecretID
						--,@SecurityStatusClearanceID =@SecurityStatusClearanceID
						--,@StatusActiveORCurrentDate =@StatusActiveORCurrentDate
						--,@StatusExpiryDate =@StatusExpiryDate
								
						,@BilletTVP =@BilletTVP
						,@SchoolTVP =@SchoolTVP 
						,@ProfessionalSchoolTVP =@ProfessionalSchoolTVP 
						,@CertificatesTVP =@CertificatesTVP
 

				------------  EDUCATION SECTION  --------------
					EXEC Usp_Import_IU_VeteranUserEducation
						@VeteranUserEducationID	= 0
						,@UserID	= @UserID
						,@CivilianEducationID	 	= @CivilianEducationID
						,@SchoolName	  = @SchoolName
						,@SchoolCompletionDate	  = @SchoolCompletionDate
						,@HaveAnySpecialtyID   = @HaveAnySpecialtyID
						,@PresentlyEnrolledAnyClassID   = @PresentlyEnrolledAnyClassID
						,@ApplyFutureStudyID  = @ApplyFutureStudyID
						,@DegreeCertificate	  = @DegreeCertificate
						,@AreaOfInterested	  = @AreaOfInterested
						----PresentStudy
						,@VeteranUserEducationPresentStudyingID  = @VeteranUserEducationPresentStudyingID
						,@PresentSchoolName  = @PresentSchoolName
						,@PresentCourseWork = @PresentCourseWork
						,@DoPlanforGraduateID  = @DoPlanforGraduateID
						,@WhenPlanforGraduate = @WhenPlanforGraduate
						----FutureStudy
						,@VeteranUserEducationFutureStudyID = @VeteranUserEducationFutureStudyID
						,@FutureSchoolName  = @FutureSchoolName
						,@FutureCourseWork = @FutureCourseWork
						,@ReasonForNeedStudy = @ReasonForNeedStudy
						,@HavebeenAcceptedIntoSchoolID = @HavebeenAcceptedIntoSchoolID
						,@SpecialtyTvp  = @SpecialtyTvp


					---------  SECTION  - PAST CIVILIAN EMPLOYMENT ------------------
					EXEC Usp_Import_IU_VeteranUserPastCivilianEmployment
							@VeteranUserPastCivilianEmploymentID = 0
							,@UserID = @UserID
							,@HadAnyCivilianEmploymentID = @HadAnyCivilianEmploymentID
							,@PastCivilianDetailType  = @PastCivilianDetailType
 

					---------  SECTION - CAREER INTEREST------------------
					EXEC Usp_Import_IU_VeteranUserCareerInterest
							@VeteranUserCareerInterestID  = 0
							,@UserID  = @UserID
							,@MinCompensation  = @MinCompensation
							,@IsFindEmployment  = @IsFindEmployment
							,@IsNotWillingToMove  = @IsNotWillingToMove
							,@DistanceWillingToCommute   = @DistanceWillingToCommute
							,@TimeWillingToCommute  = @TimeWillingToCommute
							,@IsPriorProfileCreated  = @IsPriorProfileCreated
							,@MethodToBegunSearch  = @MethodToBegunSearch
							,@IsAnyOfferYouHad  = @IsAnyOfferYouHad
							,@IsAnyOfTheseOfferAccepted  = @IsAnyOfTheseOfferAccepted
							,@ReasonForNotAcceptedOffer  = @ReasonForNotAcceptedOffer
							,@GreatestStrengths  = @GreatestStrengths
							,@GreatestWeaknesses  = @GreatestWeaknesses	
							,@ExampleOfStrengthsDemonstrated  = @ExampleOfStrengthsDemonstrated
							,@ProfessionalAchievements  = @ProfessionalAchievements
							,@QualitiesAndCharacteristicOfEmployer  = @QualitiesAndCharacteristicOfEmployer
							,@TranslateToCivilianEmployment  = @TranslateToCivilianEmployment
							,@LongTermCareerGoals  = @LongTermCareerGoals

							,@IsJobOutsideOfTargetAreaPreferrable  = @IsJobOutsideOfTargetAreaPreferrable
							,@ReasonToRemainInPresentArea  = @ReasonToRemainInPresentArea
							,@IsWillingToWorkOnNonSchedule  = @IsWillingToWorkOnNonSchedule
							,@TypeOfWorkSchedule  = @TypeOfWorkSchedule
							,@IsWillingToTravel  = @IsWillingToTravel
							,@FrequencyForTravel  = @FrequencyForTravel
							,@ReasonForOpposedToTravel  = @ReasonForOpposedToTravel
							,@WhenAvailableToBeginWork  = @WhenAvailableToBeginWork
							,@TypeOfEmploymentWillingToFind  = @TypeOfEmploymentWillingToFind
							,@OrderToAttainThisEmployment  = @OrderToAttainThisEmployment

							,@VeteranUserCareerInterestJobRequireTvp = @VeteranUserCareerInterestJobRequireTvp
							,@VeteranUserCareerInterestFormOfEmploymentTvp = @VeteranUserCareerInterestFormOfEmploymentTvp
							,@VeteranUserCareerInterestFindEmploymentTvp = @VeteranUserCareerInterestFindEmploymentTvp
							,@VeteranUserCareerInterestNotWillingToMoveTvp = @VeteranUserCareerInterestNotWillingToMoveTvp
				 
 

					---------  SECTION - ADDITIONAL SKILLS------------------
					EXEC Usp_Import_IU_VeteranUserAdditionalSkill
						@VeteranUserAdditionalSkillID=0
						,@UserID=@UserID
						,@IsMemberOfOrg=@IsMemberOfOrg
						,@IsSpeakAnyForeignLanguages=@IsSpeakAnyForeignLanguages
						,@VeteranUserAdditionalSkillMemberOfOrgTvp=@VeteranUserAdditionalSkillMemberOfOrgTvp
						,@VeteranUserAdditionalSkillDetailTvp=@VeteranUserAdditionalSkillDetailTvp 
						,@VeteranUserAdditionalSkillForeignLangTvp=@VeteranUserAdditionalSkillForeignLangTvp
						,@VeteranUserAdditionalAreaOfInterestTvp=@VeteranUserAdditionalAreaOfInterestTvp
					
 


					---------  SECTION - CASE WORKER ------------------
					IF ( NOT EXISTS ( SELECT 1 FROM CaseWorkerMessages WITH (NOLOCK)
							WHERE UserID = @UserID) )
						BEGIN
							INSERT INTO [dbo].[CaseWorkerMessages]
								([UserID]
								,[ViaquestNotes]
								,[ViaquestSummary]
								,[CaseManagerInterviewDate]
								,[CandidateInterviewDate]
								,FollowUpDate
								,ProfileStatusID
								,[CreatedBy]
								,[CreatedDate])
							VALUES
								(@UserID
								,@ViaquestNotes
								,@ViaquestSummary
								,@CaseManagerInterviewDate
								,@CandidateInterviewDate
								,@CaseManagerFollowUpDate
								,@ProfileStatusID
								,isnull((Select UserID from UserMaster Where UserEmail = @CaseWorkerEmailFromUserMaster),55)
								,GETDATE())
						END
					ELSE
						BEGIN

							UPDATE [dbo].[CaseWorkerMessages]
							   SET [ViaquestNotes] = @ViaquestNotes
								  ,[ViaquestSummary] = @ViaquestSummary
								  ,[CaseManagerInterviewDate]=@CaseManagerInterviewDate
								  ,[CandidateInterviewDate]=@CandidateInterviewDate
								  ,FollowUpDate=@CaseManagerFollowUpDate
								  ,ProfileStatusID=@ProfileStatusID
								  ,[CreatedBy] = isnull((Select UserID from UserMaster Where UserEmail = @CaseWorkerEmailFromUserMaster),55)
								  ,[CreatedDate] = GETDATE()
								WHERE UserID = @UserID
						END

 

				END
	

-------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------
----Check first Veteran candidate has with same email or mobile or phone exist. If it is not available then create veteran candidate profile in Sourcepros, otherwise need not be create.


	Declare @CandidateID INT = 0
			,@Prefix VARCHAR(10) = NULL
			,@SSN VARCHAR(250) = NULL
			,@Birthdate DATETIME = NULL
			,@Relocation BIT = 0
			,@VerifiedByEmail BIT = 1
			,@AdditionalInfo VARCHAR(max) = NULL
			,@ProfileUpdatedOn DATETIME = NULL
			,@Password NVARCHAR(100) = NULL
			,@Home VARCHAR(15) = NULL
			,@Mobile VARCHAR(15) = @CellPhone
			,@Work VARCHAR(15) = NULL
			,@Fax VARCHAR(15) = NULL
			,@OtherPhone VARCHAR(15) = NULL
			,@IsRAR BIT = 0	
	 


				SELECT @CandidateID = cand.CandidateID
				FROM dbo.CandidateMaster cand WITH (NOLOCK)
					--INNER JOIN CandidatePortal CP WITH (NOLOCK) ON cp.CandidateID = cand.CandidateID
				WHERE (
						Email = CASE 
							WHEN @EmailUserMaster <> ''
								AND @EmailUserMaster IS NOT NULL
								THEN @EmailUserMaster
							END
						--OR Mobile = CASE 
						--	WHEN @CellPhone <> ''
						--		AND @CellPhone IS NOT NULL
						--		THEN @CellPhone
						--	END
						--OR Home = CASE 
						--	WHEN @CellPhone <> ''
						--		AND @CellPhone IS NOT NULL
						--		THEN @CellPhone
						--	END
						)
					AND cand.CandidateID <> @CandidateID
					--AND CP.PortalResumeID = @VeteranUniqueID
				

		
			IF (
					@CandidateID = 0
					OR @CandidateID IS NULL
					)
				BEGIN ----------  Insert record
					INSERT INTO dbo.CandidateMaster (
					Prefix
					,FirstName
					,MiddleName
					,LastName
					,SSN
					,Birthdate
					,Email
					,Relocation
					,VerifiedByEmail
					,AdditionalInfo
					,ProfileUpdatedOn
					,Password
					,Fax
					,OtherPhoneNumber
					,Mobile
					,Home
					,WORK
					--,WorkExt
					,CreatedBy
					,CreatedDate
					,ModifiedBy
					,ModifiedDate
					,IsRAR 
					)
				VALUES (
					@Prefix
					,RTRIM(LTRIM(@FirstName))
					,RTRIM(LTRIM(@MiddleName))
					,RTRIM(LTRIM(@LastName))
					,RTRIM(LTRIM(@SSN))
					,@Birthdate
					,RTRIM(LTRIM(LOWER(@EmailUserMaster)))
					,@Relocation
					,@VerifiedByEmail
					,@AdditionalInfo
					,@ProfileUpdatedOn
					,@Password
					,@Fax
					,REPLACE(@OtherPhone,'-','')
					,REPLACE(@Mobile,'-','')
					,REPLACE(@Home,'-','')
					,REPLACE(@Work,'-','')
					--,@Extension
					,ISNULL((Select UserID from UserMaster Where UserEmail = @CaseWorkerEmailFromUserMaster),55)
					,GETDATE()
					,ISNULL((Select UserID from UserMaster Where UserEmail = @CaseWorkerEmailFromUserMaster),55)
					,GETDATE()
					,@IsRAR
					)

					SET @CandidateID = IDENT_CURRENT('CandidateMaster')		
				END
			ELSE
				--update by Haresh for  update Candidate Details
				BEGIN
					UPDATE CandidateMaster SET 
						Prefix=@Prefix
						,FirstName=@FirstName
						,MiddleName=@MiddleName
						,LastName=@LastName
						,Email=@OtherEmail
						,Mobile=@CellPhone
						WHERE CandidateID=@CandidateID
				END

			IF @CandidateID <> 0 AND @CandidateID  IS NOT NULL
				BEGIN

					IF(	NOT EXISTS (
							SELECT 1
								FROM CandidatePortal WITH(NOLOCK)
								WHERE CandidateID = @CandidateID )
								)							
					BEGIN
							INSERT INTO dbo.CandidatePortal( 
										PortalNameID,
										PortalResumeID,
										CandidateID,
										CreatedBy,
										CreatedDate,
										DateOfReferral )
							SELECT	12 --'SourceVets (ViaQuest) portalID') 
									,@VeteranUniqueID, @CandidateID, ISNULL((SELECT UserID FROM UserMaster WHERE UserEmail = @CaseWorkerEmailFromUserMaster),55), GETDATE(),  @DateOfReferral
					END 
				ELSE 
					BEGIN
						UPDATE CandidatePortal SET PortalResumeID = @VeteranUniqueID WHERE CandidateID=@CandidateID
					END
			END
			-- [CandidateContactTxn] For candidate address
			IF(	NOT EXISTS (SELECT 1
							FROM CandidateContactTxn WITH(NOLOCK)
							WHERE CandidateID = @CandidateID) AND @AddressID <> 0)
				BEGIN
					INSERT INTO [dbo].[CandidateContactTxn]([AddressID],[CandidateID])
						VALUES (@AddressID,@CandidateID)
				END

			-- [CandidateAdditionalEmail] For candidate additional emails 
				IF(	NOT EXISTS (
							SELECT 1
								FROM CandidateAdditionalEmail WITH(NOLOCK)
								WHERE CandidateID = @CandidateID AND RTRIM(LTRIM(AdditionalEmail)) = RTRIM(LTRIM(@OtherEmail))
								)
							)
					BEGIN
						
							
						INSERT INTO [dbo].CandidateAdditionalEmail (
							AdditionalEmail
							,[CandidateID]
							)
						VALUES (
								RTRIM(LTRIM(@OtherEmail))
								,@CandidateID
								)
					END
				 

			-- [CandidateRelocation] For candidate additional Location
			DELETE FROM CandidateRelocation WHERE CandidateID = @CandidateID  --AND EXISTS (SELECT 1 FROM VeteranUserCareerInterestFindEmployment m WHERE m.CityID = 

			IF EXISTS (SELECT 1 from @VeteranUserCareerInterestFindEmploymentTvp)
				BEGIN
					INSERT INTO CandidateRelocation
						(CityID,StateID, CandidateID)
							SELECT m.CityID, m.StateID, @CandidateID 
							FROM VeteranUserCareerInterestFindEmployment m
							Left JOIN CandidateRelocation C ON c.CityID = m.CityID and c.StateID = m.StateID
							 and C.CandidateID = @CandidateID
							 Where c.CityID is null and c.StateID is null
				END	

				

		END
		
	SELECT @VeteranUserID	
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

