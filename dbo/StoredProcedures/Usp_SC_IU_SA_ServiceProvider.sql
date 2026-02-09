
CREATE PROCEDURE[Usp_SC_IU_SA_ServiceProvider]
-- ==========================================================================================
-- Author:		Vaibhavi Raval
-- Create date:	11/10/2017
-- Description:	Insert / Update TSC and SourceAbled for service provider
-- ==========================================================================================
-- Add the parameters for the stored procedure here
@WorkSpaceID INT = 0,
@FirstName VARCHAR(100) = '',
@MiddleName VARCHAR(100) = '',
@LastName VARCHAR(100) = '',
@ClientName VARCHAR(250) = '',
@AboutCompany NVARCHAR(MAX) = '',
@CompanyURL NVARCHAR(100) = '',
@Email VARCHAR(100) = '',
@Password VARCHAR(100) = '',
@PlainPassword VARCHAR(100) = '',
@RelationShipID INT = 0,
@Address1 VARCHAR(100) = '',
@ZIPCODE NVARCHAR(10) = NULL,
@ContactNumber VARCHAR(100) = ' ',
@AuthorizedOfficer VARCHAR(150) = '',
@DailyContactPerson VARCHAR(150) = '',
@LinkedInProfile VARCHAR(150) = '',
@ClientID INT = 0,
@IsSubscribed BIT = 0,
@IsTermsAndCondAgreed BIT = 0,
@IsRegisterToTSCAndSA BIT = 0,
@RegisterCodeMap BIT = 0,
@JobTitle VARCHAR(100) = NULL, --Added by Drashti on 27th Nov 2019
@CompanyTypeID TINYINT = NULL, --Added by Drashti on 27th Nov 2019
@dtOrganizationType TT_SC_SupplierRegistrationTxnTablesType READONLY,
@dtSupportSvr TT_SC_SupplierRegistrationTxnTablesType READONLY,
@dtPopulationSupport TT_SC_SupplierRegistrationTxnTablesType READONLY,
@dtAgeGroupSupport TT_SC_SupplierRegistrationTxnTablesType READONLY,
@AssignJobsTypeMasterID INT = 0,
@JobEmailNotificationTypeID INT = 0,
@UserEmailLocationNotifications AS TT_SC_UserEmailLocationNotificationType READONLY, -- Added by Anthony Mallgren, Mar 2021, CAB 3713 
@SupportSvrSID VARCHAR(150) = '', -- SAIN
@IsSAIN BIT = 0, -- SAIN
@ZIPCodeID INT = 0 -- Added by Vaibhavi Raval on 17 May 2021 - to allow same zipcode in multiple city
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	IF @IsRegisterToTSCAndSA = 0
	BEGIN
		SET @IsRegisterToTSCAndSA = 1;
	END;
	-- Start TSC
	DECLARE @AddressId INT = 0
		   ,@UserIDReturn1 INT = 0
		   ,@CompanyIDReturn1 INT = 0;
	DECLARE @WID INT = 0, @CountryID INT = 0;
	DECLARE @Address_Id INT = 0;
	IF (@AuthorizedOfficer = ''
		OR @AuthorizedOfficer IS NULL)
		SET @AuthorizedOfficer = CONCAT(@FirstName, ' ', @LastName);

	-- Insert statements for procedure here
	BEGIN TRY
		--   BEGIN TRANSACTION;
		SELECT
			@FirstName = CONCAT(@FirstName, ' ', @MiddleName, ' ', @LastName)
		   ,@AuthorizedOfficer = LEFT(@AuthorizedOfficer, 50)
		   ,@ContactNumber = LEFT(@ContactNumber, 15);
		EXEC [dbo].[Usp_IU_SA_CompanyMaster] @CompanyID = 0
											,@CompanyCode = NULL
											,@CompanyName = @ClientName
											,@ISACTIVE = 0
											,@CompanyBusinessTypeTxns = 1
											,@CompanyWebsiteText = @CompanyURL
											,@CompanyMarketingSignatureText = NULL
											,@CompanyLogoImage = NULL
											,@CompanyLogoName = NULL
											,@ServiceOfferID = 1
											, -------  DEFAULT VALUE IS 1 FOR PIPELINE ATS WHEREAS FULL ATS IS EQAUL TO 2
											 @WorkSpaceID = @WID
											,@UserID = 0
											,@UserEmail = @Email
											,@Password = @PlainPassword
											,
											 --,@LocationID TINYINT = 2  -------- ( Default Value is 2 in Table )
											 --,@RoleID INT = 0
											 --,@IsActive BIT = 0
											 --,@IsRemote BIT = 0
											 @DisplayUserName = @FirstName
											,@WorkPhone = @ContactNumber
											,@Extension = NULL
											,
											 --,@CompanyID INT = 0
											 --,@IsCallScriptEnabled BIT = 0
											 --,@IsEligibleForIncentive BIT = 0
											 @ReportTo = NULL
											,
											 --,@StartDate date = '2016-01-01'
											 @EndDate = '2100-12-31'
											,@CellPhone = NULL
											,@ContactPersonName = @AuthorizedOfficer
											,@OfficeNumber = @ContactNumber
											,@Address1 = @Address1
											,@ZIPCODE = @ZIPCODE
											,@WhichSocialMedia = 'LinkedIn'
											,@ProfileUrl = @LinkedInProfile
											,@JobTitle = @JobTitle
											, --Added by Drashti on 27th Nov 2019
											 @CompanyTypeID = @CompanyTypeID
											, --Added by Drashti on 27th Nov 2019
											 @UserIDReturn = @UserIDReturn1 OUTPUT
											,@CompanyIDReturn = @CompanyIDReturn1 OUTPUT
											,@dtOrganizationType = @dtOrganizationType
											,@dtSupportSvr = @dtSupportSvr
											,@dtPopulationSupport = @dtPopulationSupport
											,@dtAgeGroupSupport = @dtAgeGroupSupport
											,@AboutCompany = @AboutCompany
											,@JobEmailNotificationTypeID = @JobEmailNotificationTypeID
											,@UserEmailLocationNotifications = @UserEmailLocationNotifications
											,@ZIPCodeID = @ZIPCodeID;

											-- added by Vaibhavi Raval on 17 May 2021 - to restrict entry in TSC for Country other than US
											SELECT @CountryID  = (select top 1 ISNULL(S.CountryID,0) from ZipCodeMaster ZM WITH(NOLOCK)
											INNER JOIN CityMaster C WITH(NOLOCK) ON ZM.CityID = C.CityID
											INNER JOIN StateMaster S WITH(NOLOCK) ON S.StateID = C.StateID
											WHERE ZM.ZipCode = @ZIPCODE)
											-- end added by Vaibhavi Raval on 17 May 2021 - to restrict entry in TSC for Country other than US

		IF @IsRegisterToTSCAndSA = 1 AND @CountryID = 1
		BEGIN
			IF NOT EXISTS (SELECT
						WorkSpaceID
					FROM TheSpectrumCareers.dbo.WorkSpaceMaster WITH (NOLOCK)
					WHERE Email = @Email)
			BEGIN
				--Insert into WorkSpaceMaster
				DECLARE @ISACTIVE BIT = 1;
				INSERT INTO TheSpectrumCareers.dbo.WorkSpaceMaster (FirstName,
				MiddleName,
				LastName,
				Email,
				[password],
				ConfirmPassword,
				RelationShipID,
				IsAppliedWithRegistration,
				ProfileCreatedOn,
				IsActive)
					VALUES (@FirstName, @MiddleName, @LastName, @Email, @Password, @Password, @RelationShipID, 1, GETDATE(), @ISACTIVE);
				SET @WID = IDENT_CURRENT('TheSpectrumCareers.dbo.WorkSpaceMaster');

				-- Insert into WorkSpaceFlagTxn
				IF NOT EXISTS (SELECT
							1
						FROM TheSpectrumCareers.dbo.WorkSpaceFlagTxn
						WHERE WorkSpaceID = @WID)
					INSERT INTO TheSpectrumCareers.dbo.WorkSpaceFlagTxn (WorkSpaceID,
					Flag,
					IsMapToSA)
						VALUES (@WID, 2, 0);
				IF EXISTS (SELECT
							1
						FROM UserMaster
						WHERE UserEmail = @Email)
				BEGIN
					UPDATE TheSpectrumCareers.DBO.WorkSpaceFlagTxn
					SET [IsMapToSA] = 1
					WHERE [WorkSpaceID] = @WID
					AND [Flag] IN (1, 2);
				END;

				--Insert into ClientMaster
				INSERT INTO TheSpectrumCareers.dbo.ClientMaster (WorkSpaceID,
				ClientName,
				AboutCompany,
				AuthorizedOfficer,
				DailyContactPerson,
				ContactNumber,
				CompanyURL,
				IsSubscribed,
				IsTermsAndCondAgreed)
					VALUES (@WID, @ClientName, @AboutCompany, @AuthorizedOfficer, @DailyContactPerson, @ContactNumber, @CompanyURL, @IsSubscribed, @IsTermsAndCondAgreed);
				SET @ClientID = IDENT_CURRENT('TheSpectrumCareers.dbo.ClientMaster');

				--Insert into WorkSpaceZipCode
				DECLARE @ZipID INT;
				IF NOT EXISTS (SELECT
							1
						FROM TheSpectrumCareers.dbo.ZIPCODEMASTER WITH (NOLOCK)
						WHERE ZipCode = @ZIPCODE)
				BEGIN
					INSERT INTO TheSpectrumCareers.dbo.ZIPCODEMASTER (ZIPCode,
					CityID,
					Latitude,
					Longitude,
					Timezone,
					DaylightSaving)
						SELECT
							ZIPCode
						   ,CityID
						   ,Latitude
						   ,Longitude
						   ,Timezone
						   ,DaylightSaving
						FROM ZIPCODEMASTER WITH (NOLOCK)
						WHERE ZipCode = @ZIPCODE;
				END;
				SET @ZipID = (SELECT
						ZipCodeID
					FROM TheSpectrumCareers.dbo.ZIPCODEMASTER WITH (NOLOCK)
					WHERE ZipCode = @ZIPCODE);

				--Insert into ClientAddress
				INSERT INTO TheSpectrumCareers.dbo.ClientAddress (ClientID,
				ZipCodeID,
				Address1)
					VALUES (@ClientID, @ZipID, @Address1);
				IF (@IsSAIN = 1)
				BEGIN
					IF (@SupportSvrSID <> '')
					BEGIN
						INSERT INTO TheSpectrumCareers.dbo.ClientSupportServicesTXN (
						--ClientSupportSvrID,
						SupportSvrID,
						ClientID)
							SELECT
								data
							   ,@ClientID
							FROM dbo.Udf_SC_Split(@SupportSvrSID, ',');

						-- Insert into workspacelinkedintxn
						INSERT INTO TheSpectrumCareers.dbo.WorkSpaceLinkedinTxn
							VALUES (@WID, @LinkedInProfile, GETDATE());
					END;
				END;
			END;
			SET @WorkSpaceID = @WID;
		END;
		ELSE
		BEGIN
			IF (@IsSAIN = 1)
			BEGIN
				IF (@SupportSvrSID <> '')
				BEGIN
					IF @ClientID = 0
					BEGIN
						SET @ClientID = (SELECT
								ClientID
							FROM TheSpectrumCareers.dbo.ClientMaster CM
							JOIN TheSpectrumCareers.dbo.WorkSpaceMaster WM
								ON CM.WorkSpaceID = WM.WorkSpaceID
								AND WM.Email = @Email);
					END;

					DELETE CSS
						FROM TheSpectrumCareers.dbo.ClientSupportServicesTXN CSS
						INNER JOIN TheSpectrumCareers.dbo.ClientMaster CM
							ON CM.ClientID = CSS.ClientID
					WHERE CSS.ClientID = @ClientID;
					INSERT INTO TheSpectrumCareers.dbo.ClientSupportServicesTXN (SupportSvrID,
					ClientID)
						--Added to Udf_SC_Split csv value
						SELECT
							data
						   ,@ClientID
						FROM dbo.Udf_SC_Split(@SupportSvrSID, ',');
				--UPDATE TheSpectrumCareers.dbo.ClientMaster
				--  SET
				--      AboutCompany = @AboutCompany,
				--      AuthorizedOfficer = @AuthorizedOfficer,
				--      DailyContactPerson = @DailyContactPerson,
				--      ContactNumber = @ContactNumber,
				--      CompanyURL = @CompanyURL
				--WHERE ClientID = @ClientID;
				END;
			END;
		END;
		SELECT
			@WID = WorkSpaceID
		FROM TheSpectrumCareers.DBO.WorkSpaceMaster
		WHERE UPPER(Email) = UPPER(@Email);
		SET @WorkSpaceID = @WID;


		--Commented By Drashti Patel on 29th Nov 2019
		DECLARE @UID INT = (SELECT
				UserID
			FROM UserMaster
			WHERE UserEmail = @Email);
		IF @RegisterCodeMap > 0
		BEGIN
			EXEC Usp_IU_SA_RegisterCodeUserMap @UserID = @UID;
		END;
		SELECT
			CONCAT(@FirstName, ' ', @LastName) AS DisplayUserName
		   ,@Email AS OrgEmail
		   ,@PlainPassword AS [OrgPassword]
		   ,@CompanyIDReturn1 AS CompanyID
		   ,@WorkSpaceID AS WorkSpaceID
		   ,(SELECT
					UserID
				FROM UserMaster
				WHERE UserEmail = @Email)
			AS UserID;
		UPDATE MarketingEmail
		SET UserId = (SELECT
				UserID
			FROM UserMaster
			WHERE UserEmail = @Email)
		WHERE Email = @Email;

		-- Added by Vaibhavi Raval on 25 Feb 2021 : to make auto assign jobs to support provider when they register and 
		IF (@UID IS NOT NULL
			AND @AssignJobsTypeMasterID <> 0)
		BEGIN
			IF (NOT EXISTS (SELECT
						1
					FROM UserJobsNotificationSettings WITH (NOLOCK)
					WHERE UserID = @UID)
				)
			BEGIN
				-- Added By Shailesh Desai on 06 March 2020
				INSERT INTO UserJobsNotificationSettings (UserID,
				AssignJobsTypeMasterID,
				JobEmailNotificationTypeID,
				CompanyID)
					VALUES (@UID, @AssignJobsTypeMasterID, @JobEmailNotificationTypeID, @CompanyIDReturn1);
			END;
			IF (@CompanyIDReturn1 > 1)
			BEGIN
				EXEC Usp_I_AssignJobstoUsersBySetting @AssignJobsTypeMasterID = @AssignJobsTypeMasterID
													 ,@UserID = @UID
													 ,@CompanyID = @CompanyIDReturn1;
			END;
		END;
	END TRY
	BEGIN CATCH
		EXEC [dbo].uspErrorHandling;
	END CATCH;
	-- End TSC

	SET NOCOUNT OFF;
END;

GO

