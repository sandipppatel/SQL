

-- Author : Toseef Khilji
-- Create date : 02 Nov 2023
-- Description : Registration Help Need Send Mail
-- EXEC usp_SC_App_Jobseeker_RegistrationHelpNeed 1396
-- =============================================
CREATE PROCEDURE [usp_SC_App_Jobseeker_RegistrationHelpNeed]
--DECLARE
@CandidateID INT = NULL
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

        -- Check if the email already exists in the database
        IF (@CandidateID IS NULL OR @CandidateID = 0)
        BEGIN
            SELECT *
            FROM DBO.UDF_GetSPStatusAndMessage(0, 207);
            RETURN;
        END;

        DECLARE @DisplayName VARCHAR(250), @Email VARCHAR(250), @CountryName VARCHAR(250), @DisabilityText VARCHAR(100), @RegistrationDate DATE;

        SELECT TOP 1 @DisplayName = vwCBD.CandidateName,
            @Email = vwCBD.Email,
            @CountryName = ISNULL(vwCBD.CountryName,'-'),
            @DisabilityText = ISNULL(DM.DisabilityText,'-'),
            @RegistrationDate = CM.CreatedDate
        FROM vw_CandidateBasicDetail vwCBD WITH (NOLOCK)
        LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = vwCBD.CandidateID
        LEFT JOIN CandidateVoluntaryDisclosureTxn CVDT WITH (NOLOCK) ON CVDT.CandidateID = vwCBD.CandidateID
        LEFT JOIN DisabilityMaster DM WITH (NOLOCK) ON DM.DisabilityID = CVDT.DisabilityID
        WHERE vwCBD.CandidateID = @CandidateID

        -- Check if data exists in vw_CandidateBasicDetail
        IF @DisplayName IS NOT NULL AND (@Email IS NOT NULL or @Email <> '')
        BEGIN
            -- Proceed with email verification and sending logic
            DECLARE @EmailTemplateID INT = 289;
            DECLARE @EmailToCandidateID INT = 0;
            DECLARE @EmailBody VARCHAR(MAX) = '', @EmailTitle VARCHAR(512) = '';

            BEGIN TRAN;
            -- Fetch email template
            SELECT @EmailBody = [EmailBody], @EmailTitle = [Subject]
            FROM TalentArbor.dbo.vw_SC_App_MergedEmailTemplate
            --WHERE TenantTemplateTxnId = @EmailTemplateID;
			WHERE Title='Jobseeker Profile Build Help'

           SET @EmailBody = REPLACE(
            REPLACE(
                REPLACE(
                    REPLACE(
                        REPLACE(@EmailBody, '#CandidateName#', @DisplayName),
                                '#CandidateEmail#', @Email
                            ),
                            '#CountryName#', @CountryName
                        ),
                        '#DisabilityText#', @DisabilityText
                    ),
                    '#RegistrationDate#', @RegistrationDate
                );


            EXEC TalentArbor.dbo.usp_SC_App_SentEmail 'tadevelopment@rangam.com', @EmailTitle, @EmailBody;

            COMMIT TRAN;

            IF @@TRANCOUNT = 0
            BEGIN
                SELECT * FROM dbo.UDF_GetSPStatusAndMessage(1, 147);
            END;
        END
        ELSE -- Data does not exist
        BEGIN
            SELECT *
            FROM dbo.UDF_GetSPStatusAndMessage(0, 155);
        END
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            SELECT *
            FROM dbo.UDF_GetSPStatusAndMessage(0, 15);
        END;

        -- Handle the error, log it, or take appropriate actions
        EXEC dbo.uspErrorHandling; -- Consider replacing this with a custom error handling procedure
    END CATCH;
END;

GO

