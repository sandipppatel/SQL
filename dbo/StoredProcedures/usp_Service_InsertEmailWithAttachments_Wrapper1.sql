
CREATE PROCEDURE [dbo].[usp_Service_InsertEmailWithAttachments_Wrapper1]  
    @EmailTo VARCHAR(MAX),  
    @EmailFrom VARCHAR(255),  
    @EmailSubject VARCHAR(500),  
    @EmailBody VARCHAR(MAX),  
    @CCTo NVARCHAR(MAX) = NULL,  
    @AttachmentsJSON NVARCHAR(MAX) = NULL,  
    @MonitoredEmail VARCHAR(255),  
    @EmailFolderName VARCHAR(500) = 'Inbox',  
    @EmailReceiveDate DATETIME = NULL,  
    @InternetMessageId VARCHAR(255) = NULL,  
    @BodyType BIT = NULL,  
    @IsMonitoredInDL BIT = 0  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    DECLARE @OutputResult TABLE (SvcID INT, Message NVARCHAR(MAX));  
    DECLARE @ATTACH AS EmailToCandidateAttachmentType;  
    DECLARE @EmailReceiveFromSvcID INT;  
    DECLARE @Domain VARCHAR(500);  
    DECLARE @ClientID INT;  
    DECLARE @UserID INT;  
    DECLARE @BCCTo NVARCHAR(MAX);  
    DECLARE @ExistingBCC NVARCHAR(MAX);  
    DECLARE @TempTable TABLE (ID INT);  
    DECLARE @FromEmailID INT;  
    DECLARE @CompanyID TINYINT = 1;  
  
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;  
  
    BEGIN TRY  
        -- 1. Validate Monitored User  
        SELECT @UserID = UserID  
        FROM [UserMaster]  
        WHERE UserEmail = @MonitoredEmail AND IsActive = 1;  
  
        IF @UserID IS NULL  
        BEGIN  
            INSERT INTO @OutputResult VALUES (NULL, N'Error: UserID not found for MonitoredEmail: ' + ISNULL(@MonitoredEmail, 'NULL'));  
            GOTO ExitWithResult;  
        END;  
  
        -- 2. Check for Duplicate Email  
        SELECT @EmailReceiveFromSvcID = EmailReceiveFromSvcID  
        FROM [EmailReceiveFromSvcMessage] WITH (UPDLOCK, HOLDLOCK)  
        WHERE LOWER(InternalExchangeMessageID) = LOWER(@InternetMessageId);  
  
        IF @EmailReceiveFromSvcID IS NOT NULL  
        BEGIN  
            BEGIN TRANSACTION;  
  
            -- Validate MonitoredEmail in FromEmailMaster  
            SELECT @FromEmailID = FromEmailID   
            FROM [FromEmailMaster] WITH(NOLOCK)  
            WHERE LOWER(Email) = LOWER(@MonitoredEmail) AND IsActive = 1;  
  
            IF @FromEmailID IS NULL  
            BEGIN  
                INSERT INTO @OutputResult VALUES (  
                    @EmailReceiveFromSvcID,   
                    N'Error: No FromEmailID found for MonitoredEmail: ' + ISNULL(@MonitoredEmail, 'NULL')  
                );  
                THROW 50001, 'Invalid MonitoredEmail in FromEmailMaster', 1;  
            END;  
  
            IF NOT EXISTS (  
                SELECT 1   
                FROM [EmailReceiveFromSvcFromEmailTxn]  
                WHERE EmailReceiveFromSvcID = @EmailReceiveFromSvcID AND FromEmailID = @FromEmailID  
            )  
            BEGIN  
                INSERT INTO [dbo].[EmailReceiveFromSvcFromEmailTxn] (  
                    EmailReceiveFromSvcID, FromEmailID, IsEmailReceivedByPA, CreatedDate  
                )  
                VALUES (@EmailReceiveFromSvcID, @FromEmailID, 1, GETDATE());  
            END;  
  
            SET @BCCTo = CASE   
                WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(ISNULL(@EmailTo, ''), ';') WHERE TRIM(value) = @MonitoredEmail)   
                  OR EXISTS (SELECT 1 FROM STRING_SPLIT(ISNULL(@CCTo, ''), ';') WHERE TRIM(value) = @MonitoredEmail)   
                  OR @IsMonitoredInDL = 1  
                THEN NULL   
                ELSE @MonitoredEmail   
            END;  
  
            IF @BCCTo IS NOT NULL  
            BEGIN  
                SELECT @ExistingBCC = BCCTo  
                FROM [EmailReceiveFromSvcBCC]  
                WHERE EmailReceiveFromSvcID = @EmailReceiveFromSvcID;  
  
                IF @ExistingBCC IS NULL  
                BEGIN  
                    INSERT INTO [EmailReceiveFromSvcBCC] (  
                        EmailReceiveFromSvcID, BCCTo, CompanyID  
                    )  
                    VALUES (@EmailReceiveFromSvcID, @MonitoredEmail, 1);  
                END  
                ELSE IF CHARINDEX(@MonitoredEmail, @ExistingBCC) = 0  
                BEGIN  
                    SET @BCCTo = @ExistingBCC + ',' + @MonitoredEmail;  
                    UPDATE [EmailReceiveFromSvcBCC]  
                    SET BCCTo = @BCCTo  
                    WHERE EmailReceiveFromSvcID = @EmailReceiveFromSvcID;  
                END;  
            END;  
  
            INSERT INTO @OutputResult VALUES (@EmailReceiveFromSvcID, N'Duplicate found, FromEmailTxn linked, BCC updated if applicable');  
            COMMIT TRANSACTION;  
            GOTO ExitWithResult;  
        END;  
  
        -- 3. Process Attachments with Length Check  
        IF @AttachmentsJSON IS NOT NULL AND @AttachmentsJSON != '[]'  
        BEGIN  
            INSERT INTO @ATTACH (AttachmentName, AttachedDocument, DocumentExtension, DocumentType)  
            SELECT   
                LEFT(AttachmentName, 255),  
                CAST('' AS XML).value('xs:base64Binary(sql:column("AttachedDocument"))', 'VARBINARY(MAX)'),  
                CASE   
                    WHEN LEN(DocumentExtension) > 50 THEN RIGHT(DocumentExtension, 50)  
                    ELSE DocumentExtension   
                END,  
                LEFT(DocumentType, 50)  
            FROM OPENJSON(@AttachmentsJSON)  
            WITH (  
                AttachmentName NVARCHAR(255),  
                AttachedDocument NVARCHAR(MAX),  
                DocumentExtension NVARCHAR(50),  
                DocumentType NVARCHAR(50)  
            )  
            WHERE DocumentExtension NOT LIKE '%[EXTERNAL]%'  
               OR DocumentExtension IS NULL;  
        END;  
  
        -- 4. Determine BCC Status  
        SET @BCCTo = CASE   
            WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(ISNULL(@EmailTo, ''), ';') WHERE TRIM(value) = @MonitoredEmail)   
              OR EXISTS (SELECT 1 FROM STRING_SPLIT(ISNULL(@CCTo, ''), ';') WHERE TRIM(value) = @MonitoredEmail)   
              OR @IsMonitoredInDL = 1  
            THEN NULL   
            ELSE @MonitoredEmail   
        END;  
  
        -- 5. Set BodyType if NULL  
        IF @BodyType IS NULL  
        BEGIN  
            SET @BodyType = CASE WHEN LEFT(@EmailBody, 5) = '<html' THEN 1 ELSE 0 END;  
        END;  
  
        -- 6. Run Svc_New  
        INSERT INTO @TempTable (ID)  
        EXEC @EmailReceiveFromSvcID = [dbo].[usp_Service_InsertEmailReceiveFromSvc_New]  
            @EmailTo = @EmailTo,  
            @EmailFrom = @EmailFrom,  
            @EmailSubject = @EmailSubject,  
            @EmailBody = @EmailBody,  
            @CCTo = @CCTo,  
            @BCCTo = @BCCTo,  
            @BodyType = @BodyType,  
            @ATTACH = @ATTACH,  
            @EmailFolderName = @EmailFolderName,  
            @EmailReceiveDate = @EmailReceiveDate;  
        SELECT @EmailReceiveFromSvcID = ID FROM @TempTable;  
  
        IF @EmailReceiveFromSvcID IS NULL  
        BEGIN  
            INSERT INTO @OutputResult VALUES (NULL, N'Error: Failed to retrieve EmailReceiveFromSvcID');  
            GOTO ExitWithResult;  
        END;  
  
        -- 7. Wrapper Transaction  
        BEGIN TRANSACTION;  
  
        INSERT INTO [EmailReceiveFromSvcMessage] (  
            EmailReceiveFromSvcID, InternalExchangeMessageID, CreatedOn  
        )  
        VALUES (@EmailReceiveFromSvcID, @InternetMessageId, GETDATE());  
  
        -- Validate MonitoredEmail in FromEmailMaster  
        SELECT @FromEmailID = FromEmailID   
        FROM [FromEmailMaster] WITH(NOLOCK)  
        WHERE LOWER(Email) = LOWER(@MonitoredEmail) AND IsActive = 1;  
  
        IF @FromEmailID IS NULL  
        BEGIN  
            INSERT INTO @OutputResult VALUES (  
                @EmailReceiveFromSvcID,   
                N'Error: No FromEmailID found for MonitoredEmail: ' + ISNULL(@MonitoredEmail, 'NULL')  
            );  
            THROW 50001, 'Invalid MonitoredEmail in FromEmailMaster', 1;  
        END;  
  
        INSERT INTO [EmailReceiveFromSvcFromEmailTxn] (  
            EmailReceiveFromSvcID, FromEmailID, IsEmailReceivedByPA, CreatedDate  
        )  
        VALUES (@EmailReceiveFromSvcID, @FromEmailID, 1, GETDATE());  
  
        SET @Domain = RIGHT(COALESCE(@EmailFrom, ''), LEN(COALESCE(@EmailFrom, '')) - CHARINDEX('@', COALESCE(@EmailFrom, '')));  
        IF @Domain != 'rangam.com' AND @EmailFrom IS NOT NULL  
        BEGIN  
            DECLARE @DomainData TABLE (  
                Domain NVARCHAR(500), ClientID INT, ClientName VARCHAR(500),  
                AccountManagerID INT, UserEmail VARCHAR(500), ClientVM VARCHAR(500), MSP VARCHAR(500)  
            );  
            INSERT INTO @DomainData  
            EXEC [dbo].[Beta_usp_GetAll_ClientDomains_PA] @DomainNamesCount = 0;  
  
            SELECT TOP 1 @ClientID = ClientID  
            FROM @DomainData  
            WHERE Domain = @Domain;  
  
            IF @ClientID IS NOT NULL AND @UserID IS NOT NULL  
            BEGIN  
                INSERT INTO [dbo].[EmailReceiveFromSvcClient] (  
                    EmailReceiveFromSvcID, ClientID, UserID, CompanyID, LinkID  
                )  
                VALUES (@EmailReceiveFromSvcID, @ClientID, @UserID, 1, NULL);  
            END;  
        END;  
  
        INSERT INTO @OutputResult VALUES (@EmailReceiveFromSvcID, N'Email inserted successfully');  
        COMMIT TRANSACTION;  
    END TRY  
    BEGIN CATCH  
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;  
        INSERT INTO @OutputResult VALUES (NULL, N'Error: ' + ERROR_MESSAGE());  
    END CATCH;  
  
ExitWithResult:  
    SELECT '{"svcid": ' + COALESCE(CAST(SvcID AS NVARCHAR(10)), 'null') + ', "message": "' + REPLACE(Message, '"', '\"') + '"}' AS Result  
    FROM @OutputResult;  
END;

GO

