
CREATE PROCEDURE[Usp_SC_SendNewSupportProviderUserEmailToPrimaryContact]
-- =============================================
-- Author:		Brett Wertz
-- Create date:	2 Mar 2021
-- Description:	Sends new support provider user email to Support Provider 
--              Primary Contact.
-- =============================================
-- Add the parameters for the stored procedure here	
@PCDisplayUserName  VARCHAR(100) = NULL,
@DisplayUserName    VARCHAR(100) = NULL,
--@UserID             VARCHAR(100) = NULL,
@UserEmail          VARCHAR(100) = NULL,
@CompanyName        VARCHAR(100) = NULL,
@PCUserEmail        VARCHAR(100) = NULL,
@RegistrationDate   VARCHAR(100) = NULL,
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
            @SiteURL            VARCHAR(100)    =
            (
                SELECT URLName+'/'
                FROM WebsiteURL WITH (NOLOCK)
                WHERE URLID = 6
            ), 
            @ATSSiteURL         VARCHAR(100)    =
            (
                SELECT URLName
                FROM WebsiteURL WITH (NOLOCK)
                WHERE URLID = 4
            ), 
            @UserID             INT             = 
            (
                SELECT UserID
                FROM UserMaster WITH (NOLOCK)
                WHERE UserEmail = @UserEmail
            ),
            @TemplateID         INT             = 158, 
            @EmailBody          VARCHAR(MAX)    = '', 
            @EmailToCandidateID INT= 0,
			@ContactPersonName VARCHAR(50) = NULL,
			@FirstName			VARCHAR(50) = NULL;

			-- Udf_SC_Splitting ContactPersonName to get first name, as Brett requested | Anthony Mallgren, March 2021, CAB 3712
			IF @CompanyID IS NOT NULL
			BEGIN
				(SELECT TOP 1 @ContactPersonName = ContactPersonName 
						FROM CompanyContactTxn
						WHERE CompanyID = @CompanyID)

				SELECT TOP 1 @FirstName = [Data] FROM dbo.Udf_SC_Split(@ContactPersonName, ' ');
			END

            -- Insert statements for procedure here
            SELECT @EmailBody = TemplateFile
            FROM TemplateMaster WITH (NOLOCK)
            WHERE TemplateID = @TemplateID;
            SET @EmailBody = REPLACE(@EmailBody, '#PCFirstName#', ISNULL(@FirstName, ''));
			SET @EmailBody = REPLACE(@EmailBody, '#CompanyName#', ISNULL(@CompanyName, ''));
            SET @EmailBody = REPLACE(@EmailBody, '#UserEmail#', ISNULL(@UserEmail, ''));
            --SET @EmailBody = REPLACE(@EmailBody, '#VerificationLink#', @ATSSiteURL+'Account/UserDetails?q='+TalentArbor.dbo.Udf_SC_Encrypt(@UserID, 'rangam', 'sarkar', 'SHA1', 2, 'OFRna73m*aze01xY', 256));
		  SET @EmailBody = REPLACE(@EmailBody, '#VerificationLink#', @ATSSiteURL+'Account/UserDetails?id='+ CAST(@UserID AS VARCHAR));
            SET @EmailBody = REPLACE(@EmailBody, '#UserDisplayName#', ISNULL(@DisplayUserName, ''));
            SET @EmailBody = REPLACE(@EmailBody, '#ATSSiteUrl#', @ATSSiteUrl);
            SET @EmailBody = REPLACE(@EmailBody, '#SiteUrl#', @SiteUrl);
			SET @EmailBody = REPLACE(@EmailBody, '#RegistrationDate#', GETDATE());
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
                @PCUserEmail,
                'A new user registered with ' + @CompanyName,
                @EmailBody,
                GETDATE(),
                1,
                NULL,
                @UserID,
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
           -- ROLLBACK TRAN;
        END CATCH;
    END;

GO

