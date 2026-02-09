
CREATE PROCEDURE[Usp_SC_SendEmailToNewSupportProviderUser]
-- =============================================
-- Author:		Brett Wertz
-- Create date:	2 Mar 2021
-- Description:	Sends email to new support provider user
-- =============================================
-- Add the parameters for the stored procedure here	
@DisplayUserName    VARCHAR(100) = NULL,
@UserEmail          VARCHAR(100) = NULL,
@PCUserEmail        VARCHAR(100) = NULL,
@CompanyName        VARCHAR(100) = NULL,
--@SiteUrl            VARCHAR(100) = NULL,
--@ATSSiteUrl         VARCHAR(100) = NULL,
@FacebookUrl        VARCHAR(100) = NULL,
@LinkedinUrl        VARCHAR(100) = NULL,
@TwitterUrl         VARCHAR(100) = NULL,
@CompanyID			INT = NULL
AS
    BEGIN
        -- SET NOCOUNT ON added to prevent extra result sets from
        -- interfering with SELECT statements.
        SET NOCOUNT ON;
        BEGIN TRY
            --BEGIN TRAN;
            DECLARE 
            @SiteURL VARCHAR(100)               =
            (
                SELECT URLName+'/'
                FROM WebsiteURL WITH (NOLOCK)
                WHERE URLID = 6
            ), 
            @ATSSiteURL VARCHAR(100)            =
            (
                SELECT URLName
                FROM WebsiteURL WITH (NOLOCK)
                WHERE URLID = 4
            ), 
            @TemplateID         INT             = 157, 
            @EmailBody          VARCHAR(MAX)    = '', 
            @EmailToCandidateID INT             = 0,
			@ContactPersonName VARCHAR(50) = NULL,
			@FirstName			VARCHAR(50) = NULL,
			@CityName			VARCHAR(100) = NULL,
			@StateShortName			VARCHAR(100) = NULL;

			-- Udf_SC_Splitting ContactPersonName to get first name, as Brett requested | Anthony Mallgren, March 2021, CAB 3712
			IF @CompanyID IS NOT NULL
			BEGIN
				SELECT TOP 1 
					@CityName = CTM.CityName, 
					@StateShortName = SM.StateShortName
				FROM CompanyMaster CM WITH (NOLOCK) 
				LEFT JOIN CompanyContactTxn CCT WITH (NOLOCK) ON CM.CompanyID = CCT.CompanyID
				INNER JOIN AddressMaster AM WITH (NOLOCK) ON CCT.AddressID = AM.AddressID
				INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON AM.ZIPCodeID = ZM.ZIPCodeID
				INNER JOIN CityMaster CTM WITH (NOLOCK) ON ZM.CityID = CTM.CityID
				INNER JOIN StateMaster SM WITH (NOLOCK) ON CTM.StateID = SM.StateID
				WHERE CM.CompanyID = @CompanyID
			END

            -- Insert statements for procedure here
            SELECT @EmailBody = TemplateFile
            FROM TemplateMaster WITH (NOLOCK)
            WHERE TemplateID = @TemplateID;

            SET @EmailBody = REPLACE(@EmailBody, '#ATSSiteUrl#', @ATSSiteURL);
            SET @EmailBody = REPLACE(@EmailBody, '#SiteUrl#', @SiteURL);
            SET @EmailBody = REPLACE(@EmailBody, '#DisplayUserName#', ISNULL(@DisplayUserName, ''));
            SET @EmailBody = REPLACE(@EmailBody, '#CityName#', ISNULL(@CityName, ''));
            SET @EmailBody = REPLACE(@EmailBody, '#StateShortName#', ISNULL(@StateShortName, ''));
            SET @EmailBody = REPLACE(@EmailBody, '#CompanyName#', ISNULL(@CompanyName, ''));
            SET @EmailBody = REPLACE(@EmailBody, '#FacebookUrl#', ISNULL(@FacebookUrl, ''));
            SET @EmailBody = REPLACE(@EmailBody, '#LinkedinUrl#', ISNULL(@LinkedinUrl, ''));
            SET @EmailBody = REPLACE(@EmailBody, '#TwitterUrl#', ISNULL(@TwitterUrl, ''));
            INSERT INTO [dbo].[EmailToCandidate]
            (
                [FromEmailID],
                [EmailTo],
                [EmailSubject],
                [EmailBody],
                [EmailSentDate],
                [EmailSentTypeID],
                [RequirementID],
                [UserID],
                [CompanyID],
		        [UserTypeID]
            )
            VALUES
            (
                1,
                @UserEmail,
                'Thank you for registering with SourceAbled',
                @EmailBody,
                GETDATE(),
                1,
                NULL,
                (
                    SELECT UserID
                    FROM UserMaster WITH (NOLOCK)
                    WHERE UserEmail = @UserEmail
                ),
                1,
		        1
            );

            SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');
            EXEC usp_IU_Replica_EmailToCandidate @EmailToCandidateID;
            --COMMIT TRAN;
        END TRY
        BEGIN CATCH
            --IF @@TRANCOUNT > 0
            --    BEGIN
                    EXEC uspErrorHandling;
                --END;
            --ROLLBACK TRAN;
        END CATCH;
    END;

GO

