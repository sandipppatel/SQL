
-- =============================================
-- Author        : Toseef Khilji
-- Create date   : 10 Nov 2023
-- Description   : Quick Apply & Register Candidate 
-- EXEC Usp_SC_APP_JobSeeker_I_QuickApplyRegistration 'sajs2@app.com', 'firstname', 'lastname' 
-- =============================================
CREATE PROCEDURE [Usp_SC_APP_JobSeeker_I_QuickApplyRegistration]
-- DECLARE
@Email VARCHAR(255) = NULL,
@FirstName VARCHAR(100) = NULL,
@LastName VARCHAR(100) = NULL,
@CountryID INT = 1,
@EthnicityID INT = 0,
@HumanRaceID INT = 0,
@GenderID INT = 0,
@RequirementID INT = 0,
@DisabilityID INT = 0,
@VeteranDisclosureID INT = 0, 
@VeteranServeIDs VARCHAR(255) = NULL,
@RegisterReferralMasterID AS INT = 0,
@OtherReferral AS NVARCHAR(500) = NULL,
@ReferralName AS NVARCHAR(500) = NULL,
@ReferralSocialMediaMasterID AS INT = NULL,
@OtherReferralSocialMedia AS NVARCHAR(500) = NULL,
@ReferralJobFairMasterID AS INT = NULL,
@OtherReferralJobFair AS NVARCHAR(500) = NULL,
@ReferralJobBoardMasterID AS INT = NULL,
@OtherReferralJobBoard AS NVARCHAR(500) = NULL,
@SupportProviderName AS NVARCHAR(500) = NULL,
@UniversityName AS NVARCHAR(500) = NULL,
@EmployerName AS NVARCHAR(500) = NULL, 
@MediaName     VARCHAR(300)   = NULL, --@MediaName
@FileExtension VARCHAR(10)    = NULL,
@MediaType     VARCHAR(255)   = NULL, --@MediaType
@MediaContent  VARBINARY(MAX) = NULL --@MediaContent

AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
               
        IF @Email IS NULL OR @Email = ''
            BEGIN
                SELECT *FROM dbo.UDF_GetSPStatusAndMessage(0, 107);
                RETURN;
             END;

        DECLARE @EmailAvailable INT = 0;

        IF Object_id('tempdb..#EmailCheckResult') IS NOT NULL
			BEGIN
                DROP TABLE #EmailCheckResult;
            END;	
    
    -- Create a temporary table to store the email existence check result
        CREATE TABLE #EmailCheckResult (
            Status INT,
            Message NVARCHAR(MAX),
            TalentChannelID INT DEFAULT NULL,
            CompanyUserTypeID INT DEFAULT NULL,
            CandidateID INT DEFAULT NULL,
            CandidateName VARCHAR(500) DEFAULT NULL
        );
        -- Check if the email already exists in the database and store the result
        INSERT INTO #EmailCheckResult
        EXEC SourceAbled.[DBO].Usp_SC_App_CheckEmailExists @Email;
        SELECT TOP 1 @EmailAvailable = [Status] FROM #EmailCheckResult;
        -- DECLARE @EmailVerified INT = 0;
        -- IF EXISTS (SELECT 1 FROM CandidateAppVerification WHERE VerificationEmail = @Email and VerificationType = 2 AND IsVerify = 1)
        --     BEGIN
        --         SET @EmailVerified = 1;
        --     END

        IF @EmailAvailable = 1 -- Email doesn't exist -- AND  @EmailVerified = 1
        BEGIN
            DECLARE @CandidateID INT = 0, @CandidateSourceMasterID INT=15, @CompanyID INT = 1,@CandidateSourceTxnID INT = 0;
            BEGIN TRAN;
                INSERT INTO [dbo].[CandidateMaster]
                        (FirstName,
                        LastName,
                        Email,
                        ProfileUpdatedOn,
                        CreatedDate,
                        IsRAR,
                        CreatedBy,
                        CompanyID,
                        CandidateSourceMasterID,
                        --CandidateSourceTxnID,
						CountryID
						)
                        VALUES
                        (
                        RTRIM(LTRIM(@FirstName)),
                        RTRIM(LTRIM(@LastName)),
                        RTRIM(LTRIM(LOWER(@Email))),
                        GETDATE(),
                        GETDATE(),
                        0,
                        1,
                        @CompanyID,
                        @CandidateSourceMasterID,
                        --@CandidateSourceTxnID,
						@CountryID
           );

                SET @CandidateID = IDENT_CURRENT('CandidateMaster');

                IF @CandidateID > 0 
                    BEGIN

                        IF NOT EXISTS(SELECT 1 FROM CandidatePortal WITH (NOLOCK) WHERE CandidateID = @CandidateID)
                        BEGIN 
                            INSERT INTO [DBO].[CandidatePortal]
                            (PortalName,
                            PortalNameID,
                            CANDIDATEID,
                            CreatedDate,
                            CreatedBy,
                            CompanyID
                            )
                            VALUES
                            ('TA',
                            21,
                            @CandidateID,
                            GETDATE(),
                            1,
                            @CompanyID
                            );
                        END;

                        INSERT INTO CandidateNotificationOnOff([IsOn],[OnDatetime],[CandidateID],[CompanyID]) VALUES(1,GETDATE(),@CandidateID,@CompanyID)


                        IF Object_id('tempdb..#DisclosureTxnResult') IS NOT NULL
                            BEGIN
                                DROP TABLE #DisclosureTxnResult;
                            END;	
                        CREATE TABLE #DisclosureTxnResult (ID INT);
                        
                        INSERT INTO #DisclosureTxnResult
                        EXEC Usp_SC_JobSeeker_IU_CandidateVoluntaryDisclosureTxn
                            @CandidateID =  @CandidateID,
                            @DisabilityID = @DisabilityID,
                            @CompanyID = @CompanyID, 
                            @VeteranDisclosureID = @VeteranDisclosureID

                        INSERT INTO #DisclosureTxnResult
                        EXEC Usp_SC_IU_CandidateRegisterReferralTxn
                        @CandidateID = @CandidateID,
                        @RegisterReferralMasterID = @RegisterReferralMasterID,
                        @OtherReferral = @OtherReferral,
                        @ReferralName = @ReferralName,
                        @ReferralSocialMediaMasterID = @ReferralSocialMediaMasterID,
                        @OtherReferralSocialMedia = @OtherReferralSocialMedia,
                        @ReferralJobFairMasterID = @ReferralJobFairMasterID,
                        @OtherReferralJobFair = @OtherReferralJobFair,
                        @ReferralJobBoardMasterID = @ReferralJobBoardMasterID,
                        @OtherReferralJobBoard = @OtherReferralJobBoard,
                        @SupportProviderName = @SupportProviderName,
                        @UniversityName = @UniversityName,
                        @EmployerName = @EmployerName

                        DECLARE @EmailBody VARCHAR(MAX) = '', @EmailTitle VARCHAR(512) = '';
                        SELECT @EmailBody = [EmailBody], @EmailTitle = [Subject]
                        FROM SourceAbled.[dbo].vw_SC_App_MergedEmailTemplate
                       -- WHERE TenantTemplateTxnId = 275;
					   WHERE Title='Job-Seeker Registration Complete'
                        SET @EmailBody = REPLACE(@EmailBody, '#FirstName#', RTRIM(LTRIM(@FirstName)));
                        EXEC SourceAbled.[dbo].usp_SC_App_SentEmail @Email, @EmailTitle,  @EmailBody;

                        -- Upload Resume Here
                        DECLARE @NewResumeID INT = 0, @CreatedOrModifiedBy INT=
                                (
                                    SELECT UserID
                                    FROM UserMaster WITH (NOLOCK)
                                    WHERE DisplayUserName = 'RTN'
                                );
                            IF(@MediaContent IS NOT NULL AND @CandidateID > 0 )
                                BEGIN
                                INSERT INTO [dbo].SubmissionResume
                                    (CandidateID,
                                    [FileName],
                                    FileExtension,
                                    FileType,
                                    FileContent,
                                    CreatedBy,
                                    CreatedDate,
                                    ModifiedBy,
                                    ModifiedDate
                                    )
                                    VALUES
                                    (@CandidateID,
                                    REPLACE(@MediaName, ',', ''),
                                    @FileExtension,
                                    @MediaType,
                                    @MediaContent,
                                    @CreatedOrModifiedBy,
                                    GETDATE(),
                                    @CreatedOrModifiedBy,
                                    GETDATE()
                                    );
                                    SELECT @NewResumeID = IDENT_CURRENT('SubmissionResume');
                                END

                                IF(@NewResumeID > 0 )
                                BEGIN
                                        EXEC[dbo].[Usp_SC_App_JobSeeker_IU_ApplyJob]
                                        @CandidateID = @CandidateID,
                                        @RequirementID = @RequirementID,
                                        @DisabilityID = @DisabilityID,
                                        @VeteranDisclosureID = @VeteranDisclosureID,
                                        @EthnicityID = @EthnicityID,
                                        @HumanRaceID = @HumanRaceID,
                                        @GenderID = @GenderID,  
                                        @ResumeID = @NewResumeID,
                                        @VeteranServeIDs = @VeteranServeIDs
                                END
                        END
            COMMIT TRAN;
        END
        ELSE
            BEGIN
                SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 19);
            END
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION
        END;
        SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 200);
        EXEC dbo.uspErrorHandling; 
    END CATCH;
END;

GO

