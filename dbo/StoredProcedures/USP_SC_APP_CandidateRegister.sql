

-- =============================================
-- Author        : Toseef Khilji
-- Create date   : 26 Oct 2023
-- Description   : Register Candidate 
-- EXEC USP_SC_APP_CandidateRegister 'sajs2@app.com', 'This is test Email', 'EMail Body'
-- =============================================
CREATE PROCEDURE [USP_SC_APP_CandidateRegister]
-- DECLARE
@Email VARCHAR(255) = NULL,
@FirstName VARCHAR(100) = NULL,
@LastName VARCHAR(100) = NULL,
@SocialSiteID INT = 0,
@CountryID INT = 1,
@DisabilityID INT=0,
@SupportContactName VARCHAR(50)=NULL,
@SupportContactPhone VARCHAR(50)=NULL,
@Relationship VARCHAR(50)=NULL,
@SupportContactEmail VARCHAR(255)=NULL,
@IsAuthorizeToDiscuss BIT=0,
@VeteranDisclosureID AS INT = 0,
@PasswordHashEncoded NVARCHAR(2048)=NULL,
@Salt NVARCHAR(2048)=NULL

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
            Message NVARCHAR(500),
            TalentChannelID INT DEFAULT NULL,
            CompanyUserTypeID INT DEFAULT NULL,
            CandidateID INT DEFAULT NULL,
            CandidateName VARCHAR(500) DEFAULT NULL
        );
        -- Check if the email already exists in the database and store the result
        INSERT INTO #EmailCheckResult
        EXEC TalentArbor.dbo.Usp_SC_App_CheckEmailExists @Email;
        SELECT TOP 1 @EmailAvailable = [Status] FROM #EmailCheckResult;

        IF @EmailAvailable = 1 -- Email doesn't exist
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
                        -- CandidateSourceTxnID,
						CountryID,
						PasswordHashEncoded,
						Salt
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
                        -- @CandidateSourceTxnID,
						@CountryID,
						@PasswordHashEncoded,
						CONVERT(varbinary(32), CONVERT(nvarchar(max),@Salt))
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
                            -- INSERT INTO CandidateTypeTxn(CandidateId,CandidateTypeId) Values(@CandidateID,1)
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
                            @SupportContactName = @SupportContactName,
                            @SupportContactPhone = @SupportContactPhone,
                            @Relationship = @Relationship,
                            @SupportContactEmail = @SupportContactEmail,
                            @IsAuthorizeToDiscuss = @IsAuthorizeToDiscuss,
                            @CompanyID = @CompanyID, 
                            @VeteranDisclosureID = @VeteranDisclosureID

                    END
            COMMIT TRAN;
                IF @@TRANCOUNT = 0
                    BEGIN
                        DECLARE @EmailBody VARCHAR(MAX) = '', @EmailTitle VARCHAR(512) = '';
                        SELECT @EmailBody = [EmailBody], @EmailTitle = [Subject]
                        FROM  TalentArbor.dbo.vw_SC_App_MergedEmailTemplate WITH(NOLOCK)
                        --WHERE TenantTemplateTxnId = 275;
						WHERE Title='Job-Seeker Registration Complete'
                        DECLARE @LinkURL VARCHAR(500) = NULL
                        SET @LinkURL=(SELECT URLName FROM dbo.WebsiteURL WITH(NOLOCK) WHERE URLID = 12) + 'job-seeker'
                        
                        SET @EmailBody = REPLACE(@EmailBody, '#FirstName#', RTRIM(LTRIM(@FirstName)));
                        SET @EmailBody = REPLACE(@EmailBody, '#LinkLogin#', RTRIM(LTRIM(@LinkURL)));

                        EXEC TalentArbor.dbo.usp_SC_App_SentEmail @Email, @EmailTitle,  @EmailBody;
                        EXEC TalentArbor.dbo.Usp_SC_JobSeeker_Login @Email;
                    END
                ELSE
                    BEGIN
                        SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 200);
                    END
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

