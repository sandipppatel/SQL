
CREATE PROCEDURE[Usp_SC_IU_JobSeeker]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	12/10/2017
-- Description:	Insert / Update TSC and SourceAbled for jobseeker
-- Update : by Vaibhavi Raval on 24 Sept 2021 - CAB 7435 (this sp line no:212)
/*-----------------------------------------------------
History
-------	
Author			Date			Description
-----------------------------------------------------
Suchit Khunt	10-06-2022		Country Id Added
Suchit/Haresh	04-10-2022		Unused Code Removed
Suchit Khunt	29-01-2022		Subscribe issue resolved
Suchit Khunt	27-02-2022		Security enhancement
-- =============================================
*/
@WorkSpaceID INT = 0,
@FirstName VARCHAR(100) = '',
@MiddleName VARCHAR(100) = '',
@LastName VARCHAR(100) = '',
@Email VARCHAR(100) = '',
@Address VARCHAR(100) = '',
@ContactNumber VARCHAR(100) = '',
@ZIPCODE NVARCHAR(10) = NULL,
@IsSubscribed BIT = 0,
@IsTermsAndCondAgreed BIT = 0,
@LinkedInProfile VARCHAR(250) = NULL,
@JobSeekerWorkSpaceID INT = 0,
@JobSeekerSupportSvrID INT = 0,
@SupportSvrSID VARCHAR(100) = '',
@JobseekereResumeID INT = 0,
@JobSeekereResumeLable VARCHAR(100) = NULL,
@JobSeekerResumeContentType VARCHAR(100) = NULL,
@JobSeekerResumeContent VARCHAR(MAX) = NULL,
@JobSeekerResumeContentBinary VARCHAR(MAX) = NULL,
@IsRegisterToTSCAndSA BIT = 0,
@JobInterests VARCHAR(1000) = NULL,
@PortalNameID INT = 1,
@TSCProfile VARCHAR(400) = NULL,
@CompanyID INT = 1,
@WorkExperienceTypeId INT = 0,
@Home VARCHAR(15) = NULL, --SAIN
@Mobile VARCHAR(15) = NULL, --SAIN
@Work VARCHAR(15) = NULL, --SAIN
@Extension VARCHAR(10) = NULL, --SAIN
@MediaName VARCHAR(100) = NULL, --SAIN
@FileExtension VARCHAR(10) = NULL,  --SAIN
@MediaType VARCHAR(100) = NULL, --SAIN
@MediaContent VARCHAR(MAX) = NULL,  --SAIN
@IsSAIN BIT = 0,  --SAIN
@ZIPCodeID INT = 0,

--Start: Added by Suchit - AS it is used in Client Portal. Do not comment it.
@ReferralFullName nvarchar(128) = NULL,
@ReferralEmail nvarchar(128) = NULL,
@TenantMasterId INT = NULL,
@CandidateSourceMasterID INT = NULL,
@ClientID INT = NULL,
@CandidateSourceTxnID INT = NULL,
@OtherClientJobRestrictTime DATETIME = NULL,
@CandidateID INT = 0,
--End:
@CountryID INT = 1,

@PasswordHash VARBINARY(128) = NULL,
@Salt VARBINARY(32) = NULL

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	IF @PortalNameID = 0
	BEGIN
		SET @PortalNameID = 1;
	END;
	IF @CompanyID = 0
	BEGIN
		SET @CompanyID = 1;
	END;
	-- Insert statements for procedure here
	BEGIN TRY
		DECLARE @ZipID INT
			   ,@JRID INT
			   ,@RSkillId INT
			   ,@PasswordTSC VARCHAR(200)
			   ,@WID INT;
		SET @PasswordTSC = 'todo for TSC';
		--IF EXISTS (SELECT 1 FROM TheSpectrumCareers.dbo.WorkSpaceMaster WITH (NOLOCK) WHERE UPPER(Email) = UPPER(@Email))
		--BEGIN
		--	SELECT
		--		@WorkSpaceID = WorkSpaceID
		--	FROM TheSpectrumCareers.dbo.WorkSpaceMaster WITH (NOLOCK)
		--	WHERE UPPER(Email) = UPPER(@Email);
		--	SET @WID = (SELECT
		--			WorkSpaceID
		--		FROM TheSpectrumCareers.dbo.WorkSpaceMaster WITH (NOLOCK)
		--		WHERE UPPER(Email) = UPPER(@Email));
		--END;
		--ELSE
		--BEGIN
		SET @WorkSpaceID = NULL;
		SET @WID = 0;
		--END;

		DECLARE @FileContent1 VARBINARY(MAX);
		--IF @PlainPassword IS NOT NULL AND @PlainPassword <> ''
		--	BEGIN
		--		SELECT @PlainPassword = [dbo].[Udf_SC_EncryDecry](@PlainPassword, 1);
		--	END;
		
		SELECT @ContactNumber = LEFT(@ContactNumber, 15),@FileContent1 = CONVERT(VARBINARY(MAX), @JobSeekerResumeContent);

		IF (@IsSAIN = 1)
			BEGIN
				SELECT @ContactNumber = LEFT(@Mobile, 15);
			END;

		SET @CandidateSourceMasterID = CASE WHEN @CandidateSourceMasterID IS NULL THEN 12 ELSE @CandidateSourceMasterID END

		EXEC [dbo].[Usp_SC_IU_CandidateResumeInfo] @CandidateID = @CandidateID
			,@Prefix = NULL
			,@FirstName = @FirstName
			,@MiddleName = @MiddleName
			,@LastName = @LastName
			,@SSN = NULL
			,@Email = @Email
			,@VerifiedByEmail = 0
			,@AdditionalInfo = NULL 
			,@Home = @Home
			,@Mobile = @ContactNumber
			,@Work = @Work
			,@Extension = @Extension
			,@Fax = NULL
			,@OtherPhone = NULL
			,@CreatedOrModifiedBy = 1 -- added by Vaibhavi Raval on 29 July 2021 for portal registration : CAB#5281
			,@MarriageStatusTypeID = 0
			,@ResumeLabel = @JobSeekereResumeLable
			,@ResumeContent = @JobSeekerResumeContent
			,@FileName = @JobSeekereResumeLable
			,@FileExtension = NULL
			,@FileType = @JobSeekerResumeContentType
			,@FileContent = @JobSeekerResumeContentBinary
			,@PortalNameID = @PortalNameID
			,@PortalResumeID = NULL
			,@FlagIDs = NULL
			,@Comment = NULL
			,@Address1 = @Address
			,@Address2 = NULL
			,@ZIPCODE = @ZIPCODE
			,@AddressID = 0
			,@IsRAR = 0
			,@CompanyID = @CompanyID
			,@WorkSpaceID = @WorkSpaceID
			,@JobInterests = @JobInterests
			,@LinkedInProfile = @LinkedInProfile
			,@WorkExperienceTypeId = @WorkExperienceTypeId
			,@ZIPCodeID = @ZIPCodeID
			,@ReferralFullName = @ReferralFullName
			,@ReferralEmail = @ReferralEmail
			,@TenantMasterId = @TenantMasterId	
			,@CandidateSourceMasterID = @CandidateSourceMasterID
			,@ClientID =@ClientID
			,@CandidateSourceTxnID = @CandidateSourceTxnID											  
			,@OtherClientJobRestrictTime = @OtherClientJobRestrictTime
			,@CountryID = @CountryID
			,@PasswordHash  = @PasswordHash
			,@Salt  = @Salt ;
		IF(@ClientID IS NULL OR @ClientID = '0')
			BEGIN
				-- add/update candidate source 
				-- added by Vaibhavi on 25 Aug 2021 for CAB 5338		
				IF EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Email = @Email AND CompanyID > 1)
					BEGIN												 			
						UPDATE CandidateMaster SET 
							CandidateSourceMasterID = 6,
							CandidateSourceTxnID = 3
						WHERE Email = @Email AND CompanyID = @CompanyID;					
					END
				ELSE IF EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Email = @Email AND CompanyID = 1)
					BEGIN												 			
						UPDATE CandidateMaster
						SET CandidateSourceMasterID = 12, -- added by Vaibhavi Raval on 24 Sept 2021 - CAB 7435
						AssignedJobCoach = 1
						WHERE Email = @Email;					
					END													 
					--end added by Vaibhavi on 25 Aug 2021 for CAB 5338
			END;								 


		----Start: SAIN
		--IF (@IsSAIN = 1)
		--	BEGIN
		--		IF @@trancount = 0
		--			BEGIN
		--				DECLARE @CIDSAIN INT = 0;
		--				SET @CIDSAIN = (SELECT ISNULL(CandidateID, 0) FROM CandidateMaster WITH(NOLOCK) WHERE Email = @Email);

		--		IF @CIDSAIN > 0
		--			AND (@MediaContent IS NOT NULL
		--			AND @MediaContent <> '')
		--		BEGIN
		--			IF (NOT EXISTS (SELECT
		--						1
		--					FROM [dbo].CandidateProfileImage WITH (NOLOCK)
		--					WHERE CandidateID = @CIDSAIN)
		--				)
		--			BEGIN
		--				INSERT INTO [dbo].CandidateProfileImage (CandidateID,
		--				[FileName],
		--				FileExtension,
		--				FileType,
		--				FileContent,
		--				CreatedDate)
		--					VALUES (@CIDSAIN, REPLACE(@MediaName, ',', ''), @FileExtension, @MediaType, CAST(@MediaContent AS VARBINARY(MAX)), GETDATE());
		--			END;
		--			ELSE
		--			BEGIN
		--				UPDATE [dbo].CandidateProfileImage
		--				SET [FileName] = REPLACE(@MediaName, ',', '')
		--				   ,FileExtension = @FileExtension
		--				   ,FileType = @MediaType
		--				   ,FileContent = CAST(@MediaContent AS VARBINARY(MAX))
		--				   ,CreatedDate = GETDATE()
		--				WHERE CandidateID = @CIDSAIN;
		--			END;
		--		END;

		--	END;
		--END;
		----END: SAIN

		DECLARE @IsExistCandidateID int=0
		SELECT @IsExistCandidateID=CandidateID FROM CandidateMaster WITH (NOLOCK) WHERE Email = @Email

		IF EXISTS (SELECT 1 FROM SendInvitationToUser WITH (NOLOCK) WHERE Email = @Email AND StatusId = 1 AND ActionTakenDate IS NULL)
			AND @IsExistCandidateID>0
			BEGIN
				UPDATE SendInvitationToUser
					SET StatusId = 2
					,IsFromPortal = 1
					,ActionTakenDate = GETDATE()
				WHERE Email = @Email;
			END;

		IF (@IsExistCandidateID>0)
			BEGIN
				IF (@IsSubscribed = 0)
					BEGIN
						INSERT INTO CandidateFlag(CandidateID,FlagID,Comment,CompanyID)
						VALUES ((SELECT CandidateID FROM CandidateMaster WITH (NOLOCK) WHERE Email = @Email), 12, 'Unsubscribed by user for email notifications', 1);						
					END;
				ELSE
				BEGIN
					DELETE FROM CandidateFlag where CandidateID = @IsExistCandidateID AND FlagID = 12;
				END;
				---- Insert into candidate type by default as 'autism at work'
				
				
			IF NOT EXISTS (SELECT 1 FROM CandidateCategoryTxn WITH (NOLOCK) WHERE CandidateID = @IsExistCandidateID)
				BEGIN
					INSERT INTO CandidateTypeTxn (CandidateId,CandidateTypeId)
					VALUES (@IsExistCandidateID, 1);

					DECLARE @CTID INT = IDENT_CURRENT('CandidateTypeTxn');
					IF(@CTID>0)
						BEGIN
							-- when verified by = 1, then auto approved this category from front portal registration
							INSERT INTO CandidateVerificationLogTxn (CandidateId,IsVerified,VerifiedDate,VerifiedBy,CandidateTypeTxnId)
							VALUES (@IsExistCandidateID, 1, GETDATE(), 1, @CTID);
						END
				END
			END

		-- added by Vaibhavi Raval on 17 May 2021 - to restrict entry in TSC for Country other than US
		
		--SELECT @CountryID  = (select top 1 ISNULL(S.CountryID,0) from ZipCodeMaster ZM WITH(NOLOCK)
		--INNER JOIN CityMaster C WITH(NOLOCK) ON ZM.CityID = C.CityID
		--INNER JOIN StateMaster S WITH(NOLOCK) ON S.StateID = C.StateID
		--WHERE ZM.ZipCode = @ZIPCODE)
		---- end added by Vaibhavi Raval on 17 May 2021 - to restrict entry in TSC for Country other than US

		--IF NOT EXISTS (SELECT
		--			WorkSpaceID
		--		FROM TheSpectrumCareers.dbo.WorkSpaceMaster WITH (NOLOCK)
		--		WHERE Email = @Email)
		--	AND @IsRegisterToTSCAndSA = 1 AND @CountryID = 1
		--BEGIN
		--	INSERT INTO TheSpectrumCareers.dbo.WorkSpaceMaster (FirstName,
		--	MiddleName,
		--	LastName,
		--	Email,
		--	[password],
		--	ConfirmPassword,
		--	RelationShipID,
		--	IsAppliedWithRegistration,
		--	ProfileCreatedOn,
		--	IsActive)
		--		VALUES (@FirstName, @MiddleName, @LastName, @Email, @PasswordTSC, @PasswordTSC, 1, -- JobSeeker RelationShip ID
		--		1, GETDATE(), 1 -- JobSeeker is by Defualt Active
		--		);
		--	SET @WorkSpaceID = IDENT_CURRENT('TheSpectrumCareers.dbo.WorkSpaceMaster');

		--	--Insert into workspaceaddress
		--	INSERT INTO TheSpectrumCareers.dbo.WorkSpaceAddress (WorkSpaceID,
		--	Address1)
		--		VALUES (@WorkSpaceID, @Address);
		--	SET @ZipID = (SELECT
		--			ZipCodeID
		--		FROM TheSpectrumCareers.dbo.ZIPCODEMASTER WITH (NOLOCK)
		--		WHERE ZipCode = @ZIPCODE);
		--	INSERT INTO TheSpectrumCareers.dbo.WorkSpaceZipCode (WorkSpaceID,
		--	ZipCodeID)
		--		VALUES (@WorkSpaceID, @ZipID);

		--	--Insert into WorkSpaceContact
		--	INSERT INTO TheSpectrumCareers.dbo.WorkSpaceContact (WorkSpaceID,
		--	ContactNumber)
		--		VALUES (@WorkSpaceID, @ContactNumber);

		--	-- Insert into WorkSpaceFlagTxn
		--	INSERT INTO TheSpectrumCareers.dbo.WorkSpaceFlagTxn (WorkSpaceID,
		--	Flag,
		--	IsMapToSA)
		--		VALUES (@WorkSpaceID, 2, 0);
		--	IF EXISTS (SELECT
		--				1
		--			FROM CandidateMaster WITH (NOLOCK)
		--			WHERE Email = @Email)
		--	BEGIN
		--		UPDATE TheSpectrumCareers.dbo.WorkSpaceFlagTxn
		--		SET [IsMapToSA] = 1
		--		WHERE [WorkSpaceID] = @WorkSpaceID
		--		AND [Flag] IN (1, 2);
		--	END;

		--	--Insert into WorkSpaceZipCode
		--	--Insert into JobSeekerWorkSpace
		--	INSERT INTO TheSpectrumCareers.dbo.JobSeekerWorkSpace (WorkSpaceID,
		--	Gender,
		--	DateOfBirth,
		--	IsWorkAuthorizationInUS,
		--	IsSupportServicesProvided,
		--	IsSubscribed,
		--	IsTermsAndCondAgreed)
		--		VALUES (@WorkSpaceID, NULL, NULL, 1, 1, @IsSubscribed, @IsTermsAndCondAgreed);
		--	SET @JobSeekerWorkSpaceID = IDENT_CURRENT('TheSpectrumCareers.dbo.JobSeekerWorkSpace');
		--	INSERT INTO TheSpectrumCareers.dbo.JobSeekerSupportServices (JobSeekerWorkSpaceID,
		--	CommuteSupport,
		--	IsPhysicalAsstNeeded,
		--	DisabilityDetails)
		--		VALUES (@JobSeekerWorkSpaceID, '', 0, NULL);
		--	SET @JobSeekerSupportSvrID = IDENT_CURRENT('TheSpectrumCareers.dbo.JobSeekerSupportServices');

		--	-- Insert into JobSeekerSupportServicesTXN
		--	INSERT INTO.TheSpectrumCareers.dbo.[JobSeekerSupportServicesTXN] ([JobSeekerSupportSvrID],
		--	[SupportSvrID])
		--		SELECT
		--			@JobSeekerSupportSvrID
		--		   ,data
		--		FROM dbo.Udf_SC_Split(@SupportSvrSID, ',');

		--	-- Insert into jobseekerresume
		--	IF @JobSeekerResumeContent IS NOT NULL
		--		OR @JobSeekerResumeContent <> ''
		--	BEGIN
		--		INSERT INTO TheSpectrumCareers.dbo.JobSeekerResume (JobSeekerResumeLabel,
		--		JobSeekerResumeContentType,
		--		CreatedDate,
		--		JobSeekerWorkSpaceID,
		--		JobSeekerResumeContent,
		--		FileExtension)
		--			VALUES (@JobSeekereResumeLable, @JobSeekerResumeContentType, GETDATE(), @JobSeekerWorkSpaceID, CAST(@JobSeekerResumeContent AS VARBINARY(MAX)), TheSpectrumCareers.dbo.UDF_Get_ExtensionFromContentType(@JobSeekerResumeContentType));

		--		--Insert into JobSeekerResumeSkillKeyword table to save job interests
		--		SET @JRID = IDENT_CURRENT('TheSpectrumCareers.dbo.JobSeekerResume');
		--		IF (@JobInterests IS NOT NULL
		--			AND @JobInterests <> '')
		--		BEGIN
		--			INSERT INTO TheSpectrumCareers.dbo.JobSeekerResumeSkillKeyword
		--				VALUES (@JRID, @JobInterests);
		--		END;
		--	END;

		--	-- Insert into workspacelinkedintxn
		--	INSERT INTO TheSpectrumCareers.dbo.WorkSpaceLinkedinTxn
		--		VALUES (@WorkSpaceID, @LinkedInProfile, GETDATE());
		--END;
		--ELSE
		--BEGIN
		--	IF @IsRegisterToTSCAndSA = 0 AND @CountryID = 1
		--		AND (@WorkSpaceID IS NOT NULL
		--		OR @WorkSpaceID <> 0)
		--	BEGIN
		--		UPDATE TheSpectrumCareers.dbo.WorkSpaceFlagTxn
		--		SET [IsMapToSA] = 0
		--		   ,Flag = 4
		--		WHERE [WorkSpaceID] = @WorkSpaceID;
		--		UPDATE TheSpectrumCareers.dbo.WorkSpaceMaster
		--		SET IsActive = 0
		--		WHERE [WorkSpaceID] = @WorkSpaceID;
		--		IF NOT EXISTS (SELECT
		--					1
		--				FROM TheSpectrumCareers.dbo.DeactivateWorkSpaceMaster WITH (NOLOCK)
		--				WHERE WorkSpaceID = @WorkSpaceID)
		--		BEGIN
		--			INSERT INTO TheSpectrumCareers.dbo.DeactivateWorkSpaceMaster
		--				VALUES (@WorkSpaceID, 1, 'Deactivate request by user from sourceabled portal');
		--		END;
		--		ELSE
		--		BEGIN
		--			UPDATE TheSpectrumCareers.dbo.DeactivateWorkSpaceMaster
		--			SET IsDeactivated = 1
		--			   ,FeedBackMessage = 'Deactivate request by user from sourceabled portal'
		--			WHERE WorkSpaceID = @WorkSpaceID;
		--		END;
		--	END;
		--	ELSE
		--	IF (@WorkSpaceID IS NOT NULL
		--		OR @WorkSpaceID <> 0) AND @CountryID = 1
		--	BEGIN
		--		UPDATE TheSpectrumCareers.dbo.WorkSpaceFlagTxn
		--		SET [IsMapToSA] = 1
		--		   ,Flag = 2
		--		WHERE [WorkSpaceID] = @WorkSpaceID;
		--		UPDATE TheSpectrumCareers.dbo.WorkSpaceMaster
		--		SET IsActive = 1
		--		WHERE [WorkSpaceID] = @WorkSpaceID;
		--		IF EXISTS (SELECT
		--					1
		--				FROM TheSpectrumCareers.dbo.DeactivateWorkSpaceMaster WITH (NOLOCK)
		--				WHERE WorkSpaceID = @WorkSpaceID)
		--		BEGIN
		--			UPDATE TheSpectrumCareers.dbo.DeactivateWorkSpaceMaster
		--			SET IsDeactivated = 0
		--			   ,FeedBackMessage = 'Reactivate request by user from sourceabled portal'
		--			WHERE WorkSpaceID = @WorkSpaceID;
		--		END;
		--	END;
		--END;
		--IF @IsRegisterToTSCAndSA = 1
		--	AND @WID > 0 AND @CountryID = 1
		--BEGIN
		--	EXEC Usp_IU_TSCProfile @Email
		--						  ,@TSCProfile;
		--END;


		SELECT CASE WHEN @MiddleName IS NOT NULL OR @MiddleName <> '' THEN 
					CONCAT(@FirstName, ' ', @MiddleName, ' ', @LastName)
				ELSE 
					CONCAT(@FirstName, ' ', @LastName)
			END AS DisplayUserName
		   ,@Email AS OrgEmail
		   ,'todo for tsc' AS [OrgPassword]
		   ,@IsExistCandidateID AS CandidateID
		   ,@WorkSpaceID AS WorkSpaceID;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END;

GO

