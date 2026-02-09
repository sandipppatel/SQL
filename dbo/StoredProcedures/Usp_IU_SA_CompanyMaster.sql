
CREATE PROCEDURE [Usp_IU_SA_CompanyMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 11-10-2017
-- Description	: Insert or update CompanyMaster for individual 
-- Revised : Brijesh, 19-04-2022, Add New Field in @CountryID and Passed Into Usp_IU_SA_UserMasterFor CAB 7845
-- Revised : Brijesh, 04-08-2022, saving by default 0 to companymaster(isctive) CAB 8255
-- Revised : Brijesh, 02-11-2022, encreased zipcode length to 10
-- Revised : Brijesh, 24-11-2022, countryid passed to sp : Usp_IU_CompanyContactTxn
-- Revised : Ravisha, 14/12/2022, Save source information about support provider, from where it is saved.(Portal,ATS,CommunityPortal)
-- Revised: by vaibhavi raval on 28 Feb 2023 - Change password to password hash for security : feedback by Pfizer
-- Revised: by Brijesh on 21 June 2023 - new fields added as per cab 9570
/*
		Parameters	: Exec [Usp_IU_CompanyMaster]			
					  @CompanyID =1
					  ,@CompanyCode=N'RCI00001'
					  ,@CompanyName=N'Rangam Consultants Inc.' 
					  ,@IsActive=1
					  ,@CompanyBusinessTypeTxns=N'3'
					  ,@CompanyWebsiteText =N'www.rangam.COM'
					  ,@CompanyMarketingSignatureText  = N'
		<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">
				<strong> </strong>
				<p class="MsoNormal" style="MARGIN: 0in 0in 0pt; LINE-HEIGHT: 12pt; mso-layout-grid-align: none">
						<strong>
								<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">#UserName#</span>
						</strong>
						<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">
								<?xml:namespace prefix = o ns = "urn:schemas-microsoft-com:office:office" /?>
								<o:p>
								</o:p>
						</span>
				</p>
				<p class="MsoNormal" style="MARGIN: 0in 0in 0pt; LINE-HEIGHT: 12pt; mso-layout-grid-align: none">
						<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">#CompanyAddress#</span>
				</p>
				<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">
						<p class="MsoNormal" style="MARGIN: 0in 0in 0pt; mso-layout-grid-align: none">
								<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">Direct No:- #DirectPhoneNo# x #Ext#<br /></span>
						</p>
						<p class="MsoNormal" style="MARGIN: 0in 0in 0pt; LINE-HEIGHT: 12pt; mso-layout-grid-align: none">
								<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">
										<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">Alt No: #MainPhoneNo#<br /></span>
								</span>
								<span>Fax: #Fax# </span>
								<br />
						</p>
				</span>
				<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">
				</span>
				<p class="MsoNormal" style="MARGIN: 0in 0in 0pt; LINE-HEIGHT: 12pt; mso-layout-grid-align: none">
				</p>
				<span style="COLOR: blue">
						<font size="3">
								<p class="MsoNormal" style="MARGIN: 0in 0in 0pt; mso-layout-grid-align: none">
										<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">Email: #DefaultEmail#<br /><font color="#0000ff"><u>#CompanyWebSite#</u></font></span>
										<br />
								</p>
						</font>
				</span>
		</span>
		<span style="COLOR: blue">
				<font size="3">
						<font face="Tms Rmn" color="#ff0000" size="1">
								<font size="2">FOR ALL CURRENT OPEN JOBS @ RANGAM </font>
						</font>
						<u>
								<font face="Tms Rmn" color="#0000ff" size="1">
										<font size="2">
												<a href="http://www.rangam.com/Adm_Preview.aspx?RequestFor=PAGE&amp;RequestedId=8">CLICK HERE</a>
										</font>
								</font>
						</u>
				</font>
		</span>
		'	
					  ,@CompanyLogoImage  = NULL
					  ,@CompanyLogoName  = NULL
	*/

-- =============================================
@CompanyID                     INT                               = 0,
@CompanyCode                   VARCHAR(20)                       = NULL,
@CompanyName                   VARCHAR(100)  = NULL,
@IsActive                      BIT                               = 0,
@CompanyBusinessTypeTxns       VARCHAR(MAX)                      = NULL,
@CompanyWebsiteText            VARCHAR(255)                      = NULL,
@CompanyMarketingSignatureText VARCHAR(MAX)                      = NULL,
@CompanyLogoImage              VARBINARY(MAX)                    = NULL,
@CompanyLogoName               VARCHAR(300)                      = NULL,
@ServiceOfferID                INT                               = 1, -------  DEFAULT VALUE IS 1 FOR PIPELINE ATS WHEREAS FULL ATS IS EQAUL TO 2
------  1 = Pipeline (SourceAbled Gold) , 2 = FULL ATS (SourceAbled Platinum), 3 = Lite (SourceAbled Silver) I. Update here and 'TRG_CompanyPackageMembership' trigger on CompanyMaster
@WorkSpaceID                   INT                               = 0,
@UserID                        INT                               = 0,
@UserEmail                     VARCHAR(255)                      = NULL,
@Password                      VARCHAR(100)                      = NULL,
--,@LocationID TINYINT = 2  -------- ( Default Value is 2 in Table )
--,@RoleID INT = 0
--,@IsActive BIT = 0
--,@IsRemote BIT = 0
@DisplayUserName               VARCHAR(25)                       = NULL,
@WorkPhone                     VARCHAR(25)                       = NULL,
@Extension                     VARCHAR(5)                        = NULL,
--,@CompanyID INT = 0
--,@IsCallScriptEnabled BIT = 0
--,@IsEligibleForIncentive BIT = 0
@ReportTo                      INT                               = NULL,
--,@StartDate date = '2016-01-01'
@EndDate                       DATE                              = NULL,
@CellPhone                     VARCHAR(25)                       = NULL,

--@CompanyContactTxnID INT = 0
--,@AddressID INT = 0
--,@CompanyID INT = 0
@ContactPersonName             VARCHAR(50)                       = '-',
@OfficeNumber                  VARCHAR(15)                       = NULL,
--,@Fax VARCHAR(15) = NULL
@Address1                      VARCHAR(200)                      = NULL,
@ZIPCode                       NVARCHAR(10)                       = NULL,
@WhichSocialMedia              VARCHAR(100)                      = 'LinkedIn',
@ProfileUrl                    VARCHAR(500)                      = NULL,
@JobTitle                      VARCHAR(100)                      = NULL, --Added by Drashti on 27th Nov 2019
@CompanyTypeID                 TINYINT                           = NULL, --Added by Drashti on 27th Nov 2019
@UserIDReturn                  INT OUTPUT,
@CompanyIDReturn               INT OUTPUT, --Apeksha;6th-Jan-2020
@dtOrganizationType            SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY, --Added by Drashti on 27th Nov 2019
@dtSupportSvr                  SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY, --Added by Drashti on 27th Nov 2019
@dtPopulationSupport           SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY, --Added by Drashti on 27th Nov 2019
@dtAgeGroupSupport             SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY, --Added by Drashti on 27th Nov 2019
@AboutCompany                  VARCHAR(1000)				     = NULL,
@JobEmailNotificationTypeID    INT                               = 0, -- Added by Anthony Mallgren, Mar 2021, CAB 3707
@UserEmailLocationNotifications AS USEREMAILLOCATIONNOTIFICATIONTYPE READONLY, -- Added by Anthony Mallgren, Mar 2021, CAB 3707 
@ZIPCodeID                      INT								=0,  -- Added by Vaibhavi Raval on 17 May 2021 - to allow same zipcode in multiple city
@CountryID                      INT								=0,
@RegistrationSource			    VARCHAR(50)						= NULL,
@PasswordHashEncoded 		    NVARCHAR(2048)					= NULL,
@Salt						    VARBINARY(32)					= NULL,
@dtCertifications SUPPLIERREGISTRATIONTXNTABLESTYPE				 READONLY,
@dtSupportLevel SUPPLIERREGISTRATIONTXNTABLESTYPE				 READONLY,
@dtRegionServed SUPPLIERREGISTRATIONTXNTABLESTYPE				 READONLY,
@dtEducationCategory SUPPLIERREGISTRATIONTXNTABLESTYPE						 READONLY,
@dtGovtAgencyCategory SUPPLIERREGISTRATIONTXNTABLESTYPE				 READONLY,
@dtProvidersCategory SUPPLIERREGISTRATIONTXNTABLESTYPE				 READONLY,
@OtherEduCategory			    VARCHAR(100)						= NULL,
@OtherGovtCategory 		    VARCHAR(100)						= NULL,
@OtherSPCategory		    VARCHAR(100)						= NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             BEGIN TRANSACTION;
             DECLARE @ID INT, @UserIDRtn INT= 0;
             --IF @IsActive = 0
             --   AND @CompanyID = 1
             --    BEGIN
             --        SET @IsActive = 1;
             --    END;
			 IF @CountryID = 0
                 BEGIN
                     SET @CountryID = 1;
                 END;
			 IF @CompanyTypeID = 0
                 BEGIN
                     SET @CompanyTypeID = null;
                 END;
             IF(@CompanyName IS NOT NULL
                AND @CompanyName <> '')
                 BEGIN
                     IF(@CompanyID = 0
                        OR NOT EXISTS
                 (
                           SELECT 1
                           FROM CompanyMaster WITH (NOLOCK)
                           WHERE CompanyID = @CompanyID
                       ))
                       AND EXISTS
                     (
                         SELECT 1
          FROM CompanyMaster WITH (NOLOCK)
                         WHERE CompanyName = @CompanyName
                     )
                         BEGIN
                             SET @ID =
                             (
                                 SELECT TOP 1 CompanyID
                                 FROM CompanyMaster WITH (NOLOCK)
                                 WHERE UPPER(CompanyName) = UPPER(@CompanyName)
                             );
                             SET @CompanyID = @ID;
                         END;
                     ELSE
                     IF(@CompanyID = 0
                        OR NOT EXISTS
                       (
                           SELECT 1
                           FROM CompanyMaster WITH (NOLOCK)
                           WHERE CompanyID = @CompanyID
                       ))
                       AND NOT EXISTS
                     (
                         SELECT 1
                         FROM CompanyMaster WITH (NOLOCK)
                         WHERE CompanyName = @CompanyName
                     )
                         BEGIN
                             INSERT INTO [dbo].CompanyMaster
                             (CompanyCode,
                              CompanyName,
                              IsActive,
                              ServiceOfferID,
                              JobTitle, --Added by Drashti on 27th Nov 2019
                              CompanyTypeID,--Added by Drashti on 27th Nov 2019
							  AboutCompany,  --Added by Nevish on 20th Apr 2020
							  CreatedBy,
							  CreatedDate,
							  RegistrationSource
                             )
                             VALUES
                             (RTRIM(LTRIM(@CompanyCode)),
                              RTRIM(LTRIM(@CompanyName)),
                              @IsActive,
                              @ServiceOfferID,
                              @JobTitle, --Added by Drashti on 27th Nov 2019
                              @CompanyTypeID,--Added by Drashti on 27th Nov 2019
							  @AboutCompany,  --Added by Nevish on 20th Apr 2020
							  0,
							  GETDATE(),
							  @RegistrationSource
                             );
                             SET @ID = IDENT_CURRENT('CompanyMaster');
                             SET @CompanyID = @ID;
                             SET @CompanyIDReturn = @ID;--Apeksha;6th-Jan-2020
                             -- MAX Job coach Users set to 5 by default
                             INSERT INTO UserSubscription
                             (CompanyID,
                  MaxUser,
                              CreatedBy,
                              CreatedDate
                             )
                             VALUES
                             (@CompanyID,
                              'bMSJ0VuNcYR4JGkrSbr8dQ==',
                              1,
                              GETDATE()
                             );

                             -- Package membership
                             INSERT INTO PackageMembership
                             (CompanyID,
                              ServiceOfferID,
                              MembershipStartDate,
                              MembershipEndDate,
                              RenewDate,
                              RenewBy,
                              IsActive
                             )
                             VALUES
                             (@CompanyID,
                              @ServiceOfferID,
                              GETDATE(),
 DATEADD(mm, 3, GETDATE()),
                              GETDATE(),
                              1,
                              1
                             );


				  	--     IF NOT EXISTS (SELECT 1 FROM [CompanyBusinessTypeTxn] WITH (NOLOCK) WHERE CompanyId = @CompanyID)
 		    --             BEGIN
						 --  INSERT INTO [dbo].[CompanyBusinessTypeTxn]
       --                      ([BusinessTypeID],
       --                       [CompanyID],
							--  CreatedBy,
							--  CreatedDate
       --                      )
       --                             SELECT TxnTableID,
       --                                    @CompanyID,
							--			   @UserID,
							--			   gETDATE()
       --                             FROM @dtOrganizationType; 
						 --END

       --                     IF NOT EXISTS (SELECT 1 FROM [CompanyPopulationSupportTxn] WITH (NOLOCK) WHERE CompanyId = @CompanyID)
 		    --             BEGIN
						 --  INSERT INTO [dbo].[CompanyPopulationSupportTxn]
       --                      ([PopulationSupportID],
       --                       [CompanyID],
							--  CreatedBy,
							--  CreatedDate
       --                      )
       --                             SELECT TxnTableID,
       --                                    @CompanyID,
							--			   @UserID,
							--			   gETDATE()
       --                             FROM @dtPopulationSupport; 
						 --END

						 --IF NOT EXISTS (SELECT 1 FROM [CompanyCertificationTxn] WITH (NOLOCK) WHERE CompanyId = @CompanyID)
 		    --             BEGIN
						 --  INSERT INTO [dbo].[CompanyCertificationTxn]
       --                      ([CertificationsID],
       --                       [CompanyID],
							--  CreatedBy,
							--  CreatedDate
       --                      )
       --                             SELECT TxnTableID,
       --                                    @CompanyID,
							--			   @UserID,
							--			   gETDATE()
       --                             FROM @dtCertifications; 
						 --END

						 --IF NOT EXISTS (SELECT 1 FROM SupportLevelTxn WITH (NOLOCK) WHERE CompanyId = @CompanyID)
 		    --             BEGIN
						 --  INSERT INTO [dbo].SupportLevelTxn
       --                      ([SupportLevelID],
       --                       [CompanyID],
							--  CreatedBy,
							--  CreatedDate
       --                      )
       --                             SELECT TxnTableID,
       --                                    @CompanyID,
							--			   @UserID,
							--			   gETDATE()
       --                             FROM @dtSupportLevel; 
						 --END

						 --IF NOT EXISTS (SELECT 1 FROM RegionServedTxn WITH (NOLOCK) WHERE CompanyId = @CompanyID)
 		    --             BEGIN
						 --  INSERT INTO [dbo].RegionServedTxn
       --                      ([RegionServedID],
       --                       [CompanyID],
							--  CreatedBy,
							--  CreatedDate
       --                      )
       --                             SELECT TxnTableID,
       --                                    @CompanyID,
							--			   @UserID,
							--			   gETDATE()
       --                             FROM @dtRegionServed; 
						 --END

                             --Add to CompanySupportServicesTXN --Added by Drashti on 28th Nov 2019
                             --INSERT INTO [dbo].[CompanySupportServicesTXN]
                             --([SupportSvrID],
                             -- [CompanyID]
                             --)
                             --       SELECT TxnTableID,
                             --              @CompanyID
                             --       FROM @dtSupportSvr;

                          
                             --Add to CompanyAgeGroupSupportTxn --Added by Drashti on 28th Nov 2019
                             --INSERT INTO [dbo].[CompanyAgeGroupSupportTxn]
                             --([AgeGroupSupportID],
                             -- [CompanyID]
                             --)
                             --       SELECT TxnTableID,
                             --              @CompanyID
                             --       FROM @dtAgeGroupSupport;

                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].CompanyMaster
                               SET
                                   CompanyCode = RTRIM(LTRIM(@CompanyCode)),
                                   CompanyName = RTRIM(LTRIM(@CompanyName)),
                                   IsActive = @IsActive,
                                   ServiceOfferID = @ServiceOfferID,
                                   JobTitle = @JobTitle, -- Added by Drashti on 27th Nov 2019
                                   CompanyTypeID = ISNULL(@CompanyTypeID, CompanyTypeID), -- Added by Drashti on 27th Nov 2019
							ModifiedBy = @UserID,
							ModifiedDate = GETDATE()
                             WHERE CompanyID = @CompanyID;
                             SET @ID = @CompanyID;
                             SET @CompanyIDReturn = @ID;--Apeksha;6th-Jan-2020
                         END;;

			 

                     --INSERT/UPDATE FOR TXNS TABLES
                     IF(@CompanyID <> 0)
                         BEGIN
                             --EXEC [usp_Company_BusinessType]
                             --     @CompanyID,
                             --     @CompanyBusinessTypeTxns;

						 EXEC Usp_IU_CompanyMasterTxns 
						 @CompanyID = @CompanyID,
						 @dtBusinessType = @dtOrganizationType,
						 @dtSupportSvr = @dtSupportSvr,
						 @dtPopulationSupport = @dtPopulationSupport,
						 @dtAgeGroupSupport = @dtAgeGroupSupport,
						 @dtEducationCategory = @dtEducationCategory,
						 @dtGovtAgencyCategory = @dtGovtAgencyCategory,
						 @dtProvidersCategory = @dtProvidersCategory,
						 @dtRegionServed = @dtRegionServed,
						 @dtSupportLevel = @dtSupportLevel,
						  @dtCertifications = @dtCertifications,
						  @OtherEduCategory = @OtherEduCategory,
						  @OtherGovtCategory = @OtherGovtCategory,
						  @OtherSPCategory = @OtherSPCategory,
						  @UserID = @UserID;

							 --EXEC Usp_IU_EducationCategoryTxn 
								--	   @CompanyID
								--	   ,@OtherEduCategory
								--	   ,@UserID
								--	   ,@dtEducationCategory;

        --                     EXEC Usp_IU_GovtAgencyCategoryTxn 
							 --           @CompanyID
								--	   ,@OtherGovtCategory
								--	   ,@UserID
								--	   ,@dtGovtAgencyCategory;

        --                     EXEC Usp_IU_ProviderCategoryTxn 
								--	   @CompanyID
								--	   ,@OtherSPCategory
								--	   ,@UserID
								--	   ,@dtProvidersCategory;

                             IF(@CompanyWebsiteText <> ''
                                AND @CompanyWebsiteText IS NOT NULL)
                                 BEGIN
                                     IF NOT EXISTS
                                     (
                                         SELECT 1
                                         FROM CompanyWebsite WITH (NOLOCK)
                                         WHERE CompanyID = @CompanyID
                                     )
                                         BEGIN
                                             INSERT INTO [dbo].CompanyWebsite
               (CompanyWebsiteText,
                                              CompanyID
                                             )
                                             VALUES
                (RTRIM(LTRIM(@CompanyWebsiteText)),
                                              @CompanyID
                           );
                                         END;
                                     ELSE
                                         BEGIN
                                             UPDATE [dbo].CompanyWebsite
                                               SET
                                                   CompanyWebsiteText = RTRIM(LTRIM(@CompanyWebsiteText))
                                             WHERE CompanyID = @CompanyID;
                                         END;
                                 END;
                             IF(@CompanyMarketingSignatureText <> ''
                                AND @CompanyMarketingSignatureText IS NOT NULL)
                                 BEGIN
                                     IF NOT EXISTS
                                     (
                                         SELECT 1
                                         FROM CompanyMarketingSignature WITH (NOLOCK)
                                         WHERE CompanyID = @CompanyID
                                     )
                                         BEGIN
                                             INSERT INTO [dbo].CompanyMarketingSignature
                                             (CompanyMarketingSignatureText,
                                              CompanyID
                                             )
                                             VALUES
                                             (RTRIM(LTRIM(@CompanyMarketingSignatureText)),
                                              @CompanyID
                                             );
                                         END;
                                     ELSE
                                         BEGIN
                                             UPDATE [dbo].CompanyMarketingSignature
                                               SET
                                                   CompanyMarketingSignatureText = RTRIM(LTRIM(@CompanyMarketingSignatureText))
                                             WHERE CompanyID = @CompanyID;
                                         END;
                                 END;
                             IF(@CompanyLogoImage <> ''
                                AND @CompanyLogoImage IS NOT NULL
                                AND @CompanyLogoName <> ''
                                AND @CompanyLogoName IS NOT NULL)
                                 BEGIN
                                     IF NOT EXISTS
                                     (
                                         SELECT 1
                                         FROM CompanyLogo WITH (NOLOCK)
                                         WHERE CompanyID = @CompanyID
                                     )
                                         BEGIN
                                             INSERT INTO [dbo].CompanyLogo
                                             (CompanyLogoImage,
                                              CompanyLogoName,
                                              CompanyID
               )
                                             VALUES
                                             (@CompanyLogoImage,
                                              RTRIM(LTRIM(@CompanyLogoName)),
                                              @CompanyID
                                             );
                                         END;
                                     ELSE
                                         BEGIN
            UPDATE [dbo].CompanyLogo
                                              SET
                                                   CompanyLogoImage = @CompanyLogoImage,
                              CompanyLogoName = RTRIM(LTRIM(@CompanyLogoName))
              WHERE CompanyID = @CompanyID;
                                         END;
                                 END;
                             IF((@ZIPCode IS NOT NULL
                                AND @ZIPCode <> '') OR @CountryID <> 0)
                                 BEGIN
                                     EXEC [dbo].[Usp_IU_CompanyContactTxn]
                                          @CompanyContactTxnID = 0,
                                          @AddressID = 0,
                                          @CompanyID = @CompanyID,
                                          @ContactPersonName = @ContactPersonName,
                                          @OfficeNumber = @OfficeNumber,
                                          @Fax = NULL,
                                          @Address1 = @Address1,
                                          @ZIPCode = @ZIPCode,
										  @PositionGroupMasterID = 0,
										  @Title = @JobTitle,
										  @Email = @UserEmail,
										  @CreatedBy = 0,
										  @ZIPCodeID = @ZIPCodeID,
										  @CountryID = @CountryID,
										  @RegistrationSource = @RegistrationSource;
                                 END;
                             --SET @Password = [dbo].[udf_EncryDecry](@Password, 1);
                             SET @Password = NULL;

							 DECLARE @JobTitleID INT
							 EXEC Usp_IU_JobTitleMaster 
								@JobTitleID = @JobTitleID OUTPUT, 
								@JobTitleText = @JobTitle

                             EXEC DBO.Usp_IU_SA_UserMaster
                                  0,
                                  @UserEmail,
                                  @Password,
                                  0,
                                  16,
                                  1, --@IsActive, 
                                  0,
                                  @DisplayUserName,
                                  @WorkPhone,
                                  @Extension,
                                  @CompanyID,
                                  0,
                                  0,
                                  NULL,
                                  NULL,
                                  NULL,
                                  @CellPhone,
                                  @WhichSocialMedia,
                                  @ProfileUrl,
                                  @UID = @UserIDRtn OUTPUT,
								  @JobTitleID = @JobTitleID,
								  @JobEmailNotificationTypeID = @JobEmailNotificationTypeID,
								  @UserEmailLocationNotifications = @UserEmailLocationNotifications, -- Added by Anthony Mallgren, Mar 2021, CAB 3707 ;					
								  @CountryID	= @CountryID,
								  @RegistrationSource = @RegistrationSource,
								  @PasswordHashEncoded = @PasswordHashEncoded,
								  @Salt = @Salt;
                         END;
                 END;
             COMMIT TRANSACTION;
             IF @@TRANCOUNT = 0
                 BEGIN
                     IF(@UserIDRtn > 0
                        OR EXISTS
                       (
                           SELECT 1
                           FROM UserMaster WITH(NOLOCK)
                           WHERE UserEmail = @UserEmail
                       ))
                         BEGIN
                             DECLARE @UID INT= @UserIDRtn;
                             IF @UserIDRtn = 0
                                OR @UserIDRtn IS NULL
                                 BEGIN
                                     SET @UID =
                                     (
                                         SELECT UserID
                                         FROM UserMaster WITH(NOLOCK)
                                         WHERE UserEmail = @UserEmail
                                     );
							   IF @UID > 0 AND @ZIPCode IS NOT NULL AND @ZIPCode <> ''
						 BEGIN
								DECLARE @STID INT =0, @CTID INT = 0, @AddID INT = 0
								SELECT @STID = StateID, @CTID = CityID, @AddID = AddressID
								FROM vw_AddressDetail WITH(NOLOCK) 
								WHERE ZipCode = @ZIPCode
								UPDATE UserMaster SET StateID = @STID, CityID = @CTID
								WHERE UserID = @UID
								DECLARE @CID INT = 0
								SELECT @CID = CompanyID
                                         FROM UserMaster WITH(NOLOCK)
                                         WHERE UserID = @UID
								UPDATE CompanyContactTxn SET AddressID = @AddID WHERE CompanyID = @CID
						    END
                                 END;
                             -- Stop assigning jobs to registered user CAB #2487
                             --EXEC [Usp_Requirement_AssignToEntrolledUser]
                             --     @UID,
                             --     @ZIPCode;
                         END;
                 END;
             RETURN @UserIDRtn;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     ROLLBACK TRANSACTION;
                 END;
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

