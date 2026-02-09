
CREATE PROCEDURE [Usp_SC_IU_JobSeeker_ClientPortal_SP]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 27-02-2023
-- Description:	Candidate Registration
-- =============================================
@FirstName VARCHAR(100) = '',
@MiddleName VARCHAR(100) = '',
@LastName VARCHAR(100) = '',
@Email VARCHAR(100) = '',
@Address VARCHAR(100) = '',
@ContactNumber VARCHAR(100) = '',
@Zipcode NVARCHAR(10) = NULL,
@IsSubscribed BIT = 0,
@IsTermsAndCondAgreed BIT = 0,
@ResumeID INT = 0,
@ResumeLable VARCHAR(100) = NULL,
@ResumeContentType VARCHAR(100) = NULL,
@ResumeContent VARCHAR(MAX) = NULL,
@ResumeContentBinary VARBINARY(MAX) = NULL,
@ResumeExtension VARCHAR(10) = NULL,
@CompanyID INT = 1,
@WorkExperienceTypeId INT = 0,
@ReferralFullName NVARCHAR(128) = NULL,
@ReferralEmail NVARCHAR(128) = NULL,
@TenantMasterId INT = NULL,
@CandidateSourceMasterID INT = NULL,
@ClientID INT = NULL,
@CandidateSourceTxnID INT = NULL,
@OtherClientJobRestrictTime DATETIME = NULL,
@CandidateID INT = 0,
@CountryID INT = 1,
@PasswordHashEncoded NVARCHAR(4000) = NULL,
@Salt VARBINARY(32) = NULL

AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @ID AS INT = 0;
		DECLARE @ZIPCodeID AS INT = 0;
		DECLARE @AddressID AS INT = 0;
		DECLARE @CityID AS INT = NULL;
		DECLARE @clientname VARCHAR(100)
		DECLARE @spclientid INT

		IF @CountryID IS NULL OR @CountryID='' OR @CountryID=0
		BEGIN
		SET @CountryID=1
		END

		SET @clientname=(SELECT ClientName From SourceAbled.dbo.ClientMaster WITH(NOLOCK) WHERE Clientid=@ClientID)
		SET @spclientid=(SELECT Clientid FROM ClientMaster WITH(NOLOCK) WHERE clientname=@clientname)
				DECLARE @PortalNameid INT,@portalName VARCHAR(255)

		SELECT @PortalNameid = PortalNameid, @portalName=PortalNameText FROM PortalNameMaster WITH(NOLOCK)
		WHERE PortalNameText='SourceAbled ATS'






		-- Fetch CityID from Zipcode
		SET @CityID = (SELECT TOP 1
				CityID
			FROM ZipCodeMaster WITH (NOLOCK)
			WHERE ZIPCode = @Zipcode);

		

	---- Fetch current AddressID
	--SET @AddressID = ISNULL((SELECT TOP 1
	--		AddressID
	--	FROM CandidateContactTxn WITH (NOLOCK)
	--	WHERE CandidateID = @CandidateID)
	--, 0);


		DECLARE @sitename NVARCHAR(128)
		DECLARE @SourceText VARCHAR(100)
		
		SET @Companyid=1

		--SELECT top 100 * FROM CandidateSourceMaster WITH(NOLOCK)
		
		SELECT @sitename=SiteName FROM SourceAbled.DBO.TenantMaster WITH(NOLOCK) WHERE TenantMasterID=@TenantMasterID
		SELECT @SourceText = SourceText FROM SourceAbled.dbo.CandidateSourceMaster WITH(NOLOCK) WHERE CandidateSourceMasterID=@CandidateSourceMasterID
		SELECT @TenantMasterId=TenantMasterid FROM TenantMaster WITH(NOLOCK) WHERE SiteName=@sitename
		SELECT @CandidateSourceMasterID=CandidateSourceMasterID FROM CandidateSourceMaster WITH(NOLOCK) WHERE SourceText=@SourceText



		-- Add/Update data into CandidateMaster
		IF NOT EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Email=@Email OR Mobile=@ContactNumber) AND @CandidateID = 0 		
		BEGIN

			INSERT INTO [dbo].[CandidateMaster] (FirstName,
			MiddleName,
			LastName,
			Email,
			CreatedBy,
			CreatedDate,
			IsRAR,
			CompanyID,
			--WorkExperienceTypeId,
			--TenantMasterId,
			--CandidateSourceMasterID,
			--ClientID,
			--CandidateSourceTxnID,
			--OtherClientJobRestrictTime,
			CountryID,
			--CityID,
			Mobile,
			Profileupdatedon,
			PasswordHashEncoded,
			Salt)
				VALUES (RTRIM(LTRIM(@FirstName)), RTRIM(LTRIM(@MiddleName)), RTRIM(LTRIM(@LastName)), RTRIM(LTRIM(LOWER(@Email))), 1, GETDATE(), 0,-- @CompanyID, @WorkExperienceTypeId, @TenantMasterId,@CandidateSourceMasterID, @spclientid,/*@CandidateSourceTxnID ,*/ @OtherClientJobRestrictTime, 
				1,@CountryID, 
				--@CityID,
				@ContactNumber,GETDATE(), @PasswordHashEncoded, @Salt);
			SET @CandidateID = IDENT_CURRENT('CandidateMaster')

			---- START: Candidate Code 
			--DECLARE @FL CHAR(1)
			--	   ,@LL CHAR(1)
			--	   ,@Code VARCHAR(100);
			--DECLARE @L INT = 0;

			--IF @FirstName IS NOT NULL
			--	AND @FirstName <> ''
			--BEGIN
			--	SET @FL = UPPER((SELECT
			--			SUBSTRING(RTRIM(LTRIM(@FirstName)), 0, 2))
			--	);
			--END;
			--IF @LastName IS NOT NULL
			--	AND @LastName <> ''
			--BEGIN
			--	SET @LL = UPPER((SELECT
			--			SUBSTRING(RTRIM(LTRIM(@LastName)), 0, 2))
			--	);
			--END;

			--SET @L =
			--CASE
			--	WHEN @CandidateID <> 0 THEN (SELECT
			--				LEN(@CandidateID))
			--	ELSE 0
			--END;

			--SET @Code = (SELECT
			--		(@FL + SUBSTRING(CONVERT(VARCHAR(255), NEWID()), 0, (8 - @L)) + @LL) + CAST(@CandidateID AS VARCHAR));
			--IF EXISTS (SELECT
			--			1
			--		FROM CandidateMaster WITH (NOLOCK)
			--		WHERE CandidateCode = @Code)
			--BEGIN
			--	SET @Code = (SELECT
			--			(@FL + SUBSTRING(CONVERT(VARCHAR(255), NEWID()), 0, (8 - @L)) + @LL) + CAST(@CandidateID AS VARCHAR));
			--END;
			--IF (SELECT
			--			CandidateCode
			--		FROM CandidateMaster WITH (NOLOCK)
			--		WHERE CandidateID = @CandidateID)
			--	IS NULL
			--	OR (SELECT
			--			CandidateCode
			--		FROM CandidateMaster WITH (NOLOCK)
			--		WHERE CandidateID = @CandidateID)
			--	= ''
			--BEGIN
			--	UPDATE [dbo].[CandidateMaster]
			--	SET CandidateCode = @Code
			--	WHERE CandidateID = @CandidateID;
			--END;
			---- END: Candidate Code

		END;
		 


			IF @Zipcode IS NOT NULL AND  @ZIPCode != ''
			BEGIN
			    
				-- Fetch ZipCodeID from Zipcode
				SET @ZIPCodeID = (SELECT TOP 1
						ZIPCodeID
					FROM ZipCodeMaster WITH (NOLOCK)
					WHERE ZIPCode = @Zipcode);

					if @ZIPCodeID = 0 
					BEGIN
						SET @ZIPCodeID = null
					END

					IF @ZIPCodeID > 0 
					BEGIN
						SET @AddressID=(SELECT Top 1 Addressid FROM AddressMaster WHERE ZIPCodeID=@ZIPCodeID)
						EXEC dbo.usp_IU_AddressMaster_SP
                          --@Address1 = @Address1,
                          --@Address2 = @Address2,
                          @ZIPCode = @ZIPCode,
						  @ZIPCodeID = @ZIPCodeID,
                          @AddressID = @AddressID,
						  @CompanyID = 1,
						  @CountryID = @CountryID,
						  @CityID = 0,
                          @ID = @ID OUTPUT; 
						  

						  IF(@ID > 0 AND NOT EXISTS(SELECT 1 FROM dbo.CandidateContactTxn WITH (NOLOCK) WHERE CandidateID = @CandidateID))
                                BEGIN
                                    INSERT INTO [dbo].[CandidateContactTxn]
                                        ([AddressID], CandidateID)
                                        VALUES(@ID, @CandidateID);
                                END
                                ELSE 
                                BEGIN
                                    UPDATE [dbo].[CandidateContactTxn] SET
                                        [AddressID] = @ID
                                    WHERE CandidateID = @CandidateID;
                                END
					END
					 
			END
		


		-- Add/Update data into CandidateResume
		IF (@ResumeLable IS NOT NULL
			AND @ResumeContent IS NOT NULL)
		BEGIN
			IF (NOT EXISTS (SELECT
						1
					FROM CandidateResume WITH (NOLOCK)
					WHERE CandidateID = @CandidateID)
				)
			BEGIN
				INSERT INTO [dbo].CandidateResume (ResumeLabel,
				ResumeContent,
				CreatedDate,
				CandidateID,
				CompanyID)
					VALUES (@ResumeLable, @ResumeContent, GETDATE(), @CandidateID, 1);

			   INSERT INTO [dbo].DisplayCandidateResume (
						CandidateID,
						HTMLResumeContent,
						CompanyID)
					VALUES (@CandidateID, @ResumeContent, 1);
			END;
			ELSE
			BEGIN
				UPDATE CandidateResume
				SET ResumeLabel = @ResumeLable
				   ,ResumeContent = @ResumeContent
				WHERE CandidateID = @CandidateID;
			END;

			 
			-- Add/Update data into SubmissionResume
			INSERT INTO [dbo].SubmissionResume (CandidateID,
			[FileName],
			FileExtension,
			FileType,
			FileContent,
			CreatedBy,
			CreatedDate,
			CompanyID)
				VALUES (@CandidateID, REPLACE(@ResumeLable, ',', ''), @ResumeExtension, @ResumeContentType, @ResumeContentBinary, @CandidateID, GETDATE(), 1);
		END;



					IF NOT EXISTS
					(
						SELECT 1
						FROM dbo.CandidatePortal WITH (NOLOCK)
						WHERE CandidateID = @CandidateID
					)
						BEGIN
						INSERT INTO [CandidatePortal]
							(PortalName,
							PortalNameID,
							CANDIDATEID,
							CreatedDate,
							CreatedBy
						--  ProfileUrl
							)
							VALUES
							(@PortalName,
							@PortalNameid,
							@CandidateID,
							GETDATE(),
							1
							-- @ProfileUrl
							);
						END;

		---- Add/Update CandidateReferral
		--IF (@ReferralEmail != ''
		--	AND @ReferralEmail IS NOT NULL
		--	AND @ReferralFullName != ''
		--	AND @ReferralFullName IS NOT NULL)
		--BEGIN
		--	EXEC dbo.Usp_SC_IU_CandidateReferral @CandidateID = @CandidateID
		--										,@ReferredName = @ReferralFullName
		--										,@ReferredEmail = @ReferralEmail
		--										,@ClientID = @ClientID;
		--END;

		--SELECT
		--	@CandidateID;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

