  
/*  ──────────────────────────────────────────────────────────────────────────  
    usp_Service_InsertEmailWithAttachments_PA  
    All data sources now point to TalentArbor.  
    ────────────────────────────────────────────────────────────────────────── */  
CREATE PROCEDURE  [dbo].[usp_Service_Insert_EmailWithAttachments_PA]  
    @EmailTo            VARCHAR(MAX),  
    @EmailFrom          VARCHAR(255),  
    @EmailSubject       VARCHAR(500),  
    @EmailBody          VARCHAR(MAX),  
    @CCTo               NVARCHAR(MAX) = NULL,    @AttachmentsJSON    NVARCHAR(MAX) = NULL,  
    @MonitoredEmail     VARCHAR(255),  
    @EmailFolderName    VARCHAR(500) = 'Inbox',  
    @EmailReceiveDate   DATETIME      = NULL,  
    @InternetMessageId  VARCHAR(255)  = NULL,  
    @BodyType           BIT           = NULL,  
    @IsMonitoredInDL    BIT           = 0  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    /* ─────────────────  variable declarations  ───────────────── */  
    DECLARE @OutputResult TABLE (SvcID INT, Message NVARCHAR(MAX));  
    DECLARE @ATTACH    AS EmailToCandidateAttachmentType;  
    DECLARE @EmailReceiveFromSvcID INT;  
    DECLARE @Domain   VARCHAR(500);  
    DECLARE @ClientID INT;  
    DECLARE @UserID   INT;  
    DECLARE @BCCTo    NVARCHAR(MAX);  
    DECLARE @ExistingBCC NVARCHAR(MAX);  
    DECLARE @TempTable TABLE (ID INT);  
    DECLARE @FromEmailID INT;  
    DECLARE @CompanyID  TINYINT = 1;  
  
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;  
  
    BEGIN TRY  
    /* ───────────── 1. Validate monitored user ───────────── */  
        SELECT @UserID = UserID  
        FROM  TalentArbor.dbo.UserMaster   -- was SOURCEPROS  
        WHERE UserEmail = @MonitoredEmail  
          AND IsActive  = 1;  
  
        IF @UserID IS NULL  
        BEGIN  
            INSERT INTO @OutputResult VALUES  
              (NULL, N'Error: UserID not found for MonitoredEmail: ' +  
                     ISNULL(@MonitoredEmail,'NULL'));  
            GOTO ExitWithResult;  
        END  
  
    /* ───────────── 2. Duplicate check in new header table ───────────── */  
        SELECT @EmailReceiveFromSvcID = EmailReceiveFromSvcID  
        FROM   dbo.EmailReceiveFromSvcHeader WITH (UPDLOCK, HOLDLOCK)  
        WHERE  LOWER(InternalExchangeMessageID) = LOWER(@InternetMessageId);  


        IF @EmailReceiveFromSvcID IS NOT NULL  
        BEGIN  
            BEGIN TRANSACTION;  
  
            /* validate monitored mailbox in FromEmailMaster (TalentArbor) */  
            SELECT @FromEmailID = FromEmailID  
            FROM   TalentArbor.dbo.FromEmailMaster WITH (NOLOCK)  -- was SOURCEPROS  
            WHERE  LOWER(Email) = LOWER(@MonitoredEmail)  
              AND  IsActive = 1;  
  
            IF @FromEmailID IS NULL  
            BEGIN  
                INSERT INTO @OutputResult VALUES  
                  (@EmailReceiveFromSvcID,  
                   N'Error: No FromEmailID found for MonitoredEmail: ' +  
                   ISNULL(@MonitoredEmail,'NULL'));  
                THROW 50001, 'Invalid MonitoredEmail in FromEmailMaster', 1;  
            END  
  
            /* BCC handling (unchanged) */  
            SET @BCCTo = CASE  
                WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(ISNULL(@EmailTo,''), ';')  
                             WHERE TRIM(value)=@MonitoredEmail)  
                  OR EXISTS (SELECT 1 FROM STRING_SPLIT(ISNULL(@CCTo,''), ';')  
                             WHERE TRIM(value)=@MonitoredEmail)  
                  OR @IsMonitoredInDL = 1  
                THEN NULL  
                ELSE @MonitoredEmail  
            END;  
  
            IF @BCCTo IS NOT NULL  
            BEGIN  
                SELECT @ExistingBCC = BCCTo  
                FROM   TalentArbor.dbo.EmailReceiveFromSvcBCC   -- was SOURCEPROS  
                WHERE  EmailReceiveFromSvcID = @EmailReceiveFromSvcID;  
  
                IF @ExistingBCC IS NULL  
                BEGIN  
                    INSERT INTO TalentArbor.dbo.EmailReceiveFromSvcBCC  
                          (EmailReceiveFromSvcID, BCCTo, CompanyID)  
              VALUES (@EmailReceiveFromSvcID, @MonitoredEmail, 1);  
                END  
                ELSE IF CHARINDEX(@MonitoredEmail, @ExistingBCC) = 0  
                BEGIN  
                    SET @BCCTo = @ExistingBCC + ',' + @MonitoredEmail;  
                    UPDATE TalentArbor.dbo.EmailReceiveFromSvcBCC  
                    SET    BCCTo = @BCCTo  
                    WHERE  EmailReceiveFromSvcID = @EmailReceiveFromSvcID;  
                END  
            END  
  
            INSERT INTO @OutputResult VALUES  
              (@EmailReceiveFromSvcID,  
               N'Duplicate found; BCC updated if applicable');  
            COMMIT TRANSACTION;  
            GOTO ExitWithResult;  
        END  
  -- attachments  
IF @AttachmentsJSON IS NOT NULL AND @AttachmentsJSON <> '[]'  
BEGIN  
    BEGIN TRY  
        -- Temporary table for staging attachments  
        DECLARE @AttachmentStaging TABLE (  
            AttachmentName    NVARCHAR(255),  
            AttachedDocument  VARBINARY(MAX),  
            DocumentExtension NVARCHAR(50),  
            DocumentType      NVARCHAR(50),  
            ErrorMessage      NVARCHAR(MAX)  
        );  
  
        -- Parse JSON and clean base64  
        INSERT INTO @AttachmentStaging (  
            AttachmentName, AttachedDocument, DocumentExtension,  
            DocumentType, ErrorMessage  
        )  
        SELECT  
            LEFT(AttachmentName, 255),  
            TRY_CAST('' AS XML).value(  
                'xs:base64Binary(sql:column("CleanedBase64"))',  
                'VARBINARY(MAX)'  
            ),  
            DocumentExtension,  
            DocumentType,  
            CASE  
                WHEN TRY_CAST('' AS XML).value(  
                    'xs:base64Binary(sql:column("CleanedBase64"))',  
                    'VARBINARY(MAX)'  
                ) IS NULL THEN 'Failed to decode base64 for ' + AttachmentName  
                ELSE NULL  
            END  
        FROM (  
            SELECT  
                AttachmentName,  
                DocumentExtension,  
                DocumentType,  
                -- Enhanced cleaning: remove prefix and trim whitespace  
                LTRIM(RTRIM(  
                    CASE  
                        WHEN AttachedDocument LIKE 'data:%base64,%'  
                            THEN SUBSTRING(AttachedDocument, CHARINDEX(',', AttachedDocument) + 1, LEN(AttachedDocument))  
                        WHEN AttachedDocument LIKE 'data:%'  
                            THEN SUBSTRING(AttachedDocument, CHARINDEX(',', AttachedDocument) + 1, LEN(AttachedDocument))  
                        ELSE AttachedDocument  
                    END  
                )) AS CleanedBase64  
            FROM OPENJSON(@AttachmentsJSON)  
            WITH (  
                AttachmentName     NVARCHAR(255),  
                AttachedDocument   NVARCHAR(MAX),  
                DocumentExtension  NVARCHAR(50),  
                DocumentType       NVARCHAR(50)  
            )  
        ) AS src  
        WHERE CleanedBase64 IS NOT NULL AND LEN(CleanedBase64) > 0;  
  
        -- Insert successfully decoded attachments  
        INSERT INTO @ATTACH (AttachmentName, AttachedDocument,  
                             DocumentExtension, DocumentType)  
        SELECT  
            AttachmentName,  
            AttachedDocument,  
            DocumentExtension,  
            DocumentType  
        FROM @AttachmentStaging  
        WHERE ErrorMessage IS NULL;  
  
        -- Log decoding failures  
        IF EXISTS (SELECT 1 FROM @AttachmentStaging WHERE ErrorMessage IS NOT NULL)  
        BEGIN  
            DECLARE @ErrorMsg NVARCHAR(MAX) = 'Failed to process attachments: ' +  
                STUFF((  
                    SELECT ', ' + ErrorMessage  
                    FROM @AttachmentStaging  
                    WHERE ErrorMessage IS NOT NULL  
                    FOR XML PATH('')  
                ), 1, 2, '');  
            INSERT INTO @OutputResult VALUES (NULL, @ErrorMsg);  
        END  
    END TRY  
    BEGIN CATCH  
        INSERT INTO @OutputResult VALUES  
            (NULL, 'Attachment processing error: ' + ERROR_MESSAGE());  
    END CATCH  
END  
  
/* ───────────── 4. Determine BCC (unchanged) ───────────── */  
        SET @BCCTo = CASE  
            WHEN EXISTS (SELECT 1 FROM STRING_SPLIT(ISNULL(@EmailTo,''), ';')  
                         WHERE TRIM(value)=@MonitoredEmail)  
              OR EXISTS (SELECT 1 FROM STRING_SPLIT(ISNULL(@CCTo,''), ';')  
                         WHERE TRIM(value)=@MonitoredEmail)  
              OR @IsMonitoredInDL = 1  
            THEN NULL  
            ELSE @MonitoredEmail  
        END;  
  
    /* ───────────── 5. BodyType default (unchanged) ───────────── */  
        IF @BodyType IS NULL  
            SET @BodyType = CASE WHEN LEFT(@EmailBody,5) = '<html' THEN 1 ELSE 0 END;  
  
    /* ───────────── 6. Call underlying “insert email” SP ───────────── */  
        INSERT INTO @TempTable (ID)  
        EXEC @EmailReceiveFromSvcID = dbo.usp_Service_InsertEmailReceiveFromSvc_New  
             @EmailTo          = @EmailTo,  
             @EmailFrom        = @EmailFrom,  
             @EmailSubject     = @EmailSubject,  
             @EmailBody        = @EmailBody,  
             @CCTo             = @CCTo,  
             @BCCTo            = @BCCTo,  
             @BodyType         = @BodyType,  
             @ATTACH           = @ATTACH,  
             @EmailFolderName  = @EmailFolderName,  
             @EmailReceiveDate = @EmailReceiveDate;  
  
        SELECT @EmailReceiveFromSvcID = ID FROM @TempTable;  
  
        IF @EmailReceiveFromSvcID IS NULL  
        BEGIN  
            INSERT INTO @OutputResult VALUES  
              (NULL, N'Error: Failed to retrieve EmailReceiveFromSvcID');  
            GOTO ExitWithResult;  
        END  
  
    /* ───────────── 7. Up‑sert into EmailReceiveFromSvcHeader ───────────── */  
        BEGIN TRANSACTION;  
  
        MERGE dbo.EmailReceiveFromSvcHeader WITH (HOLDLOCK) AS tgt  
        USING (SELECT  
                   LOWER(@InternetMessageId) AS InternalExchangeMessageID,  
                   @EmailReceiveFromSvcID    AS EmailReceiveFromSvcID,  
                   GETDATE()                 AS EmailRecordCreatedOn,  
                   CASE WHEN @AttachmentsJSON IS NULL OR @AttachmentsJSON='[]'  
                        THEN 0 ELSE 1 END     AS HasAttachments  
              ) AS src  
        ON (LOWER(tgt.InternalExchangeMessageID) = src.InternalExchangeMessageID)  
        WHEN MATCHED  
            THEN UPDATE SET  
                 tgt.EmailReceiveFromSvcID = src.EmailReceiveFromSvcID,  
                 tgt.EmailRecordCreatedOn  = src.EmailRecordCreatedOn,  
                 tgt.HasAttachments        = src.HasAttachments,  
                 tgt.Synced                = 1,  
                 tgt.SyncedOn              = GETDATE()  
        WHEN NOT MATCHED  
            THEN INSERT (InternalExchangeMessageID,  
                         EmailReceiveFromSvcID,  
                         EmailRecordCreatedOn,  
                         HasAttachments,  
                         Synced,  
                         SyncedOn,  
                         CreatedOn)  
                 VALUES(src.InternalExchangeMessageID,  
                        src.EmailReceiveFromSvcID,  
                        src.EmailRecordCreatedOn,  
                        src.HasAttachments,  
                        1,  
                        GETDATE(),  
                        GETDATE());  
  
    /* ───────────── 8. Down‑stream look‑ups / domain logic ───────────── */  
        /* Validate monitored mailbox again (TalentArbor) */  
        SELECT @FromEmailID = FromEmailID  
        FROM   TalentArbor.dbo.FromEmailMaster WITH (NOLOCK)  -- was SOURCEPROS  
        WHERE  LOWER(Email) = LOWER(@MonitoredEmail)  
          AND  IsActive     = 1;  
  
        IF @FromEmailID IS NULL  
        BEGIN  
            INSERT INTO @OutputResult VALUES  
              (@EmailReceiveFromSvcID,  
               N'Error: No FromEmailID found for MonitoredEmail: ' +  
               ISNULL(@MonitoredEmail,'NULL'));  
            THROW 50001, 'Invalid MonitoredEmail in FromEmailMaster', 1;  
        END  
  
        /* link email to FromEmailTxn */  
        INSERT INTO dbo.EmailReceiveFromSvcFromEmailTxn  
              (EmailReceiveFromSvcID, FromEmailID,  
               IsEmailReceivedByPA, CreatedDate)  
        VALUES (@EmailReceiveFromSvcID, @FromEmailID, 1, GETDATE());  
  
        /* domain → client mapping (unchanged) */  
        SET @Domain = RIGHT(COALESCE(@EmailFrom,''),  
                            LEN(COALESCE(@EmailFrom,'')) -  
                            CHARINDEX('@',COALESCE(@EmailFrom,'')));  
  
        IF @Domain <> 'rangam.com' AND @EmailFrom IS NOT NULL  
        BEGIN  
            DECLARE @DomainData TABLE  
            (Domain NVARCHAR(500), ClientID INT, ClientName VARCHAR(500),  
             AccountManagerID INT, UserEmail VARCHAR(500),  
             ClientVM VARCHAR(500), MSP VARCHAR(500));  
  
            INSERT INTO @DomainData  
            EXEC dbo.Beta_usp_GetAll_ClientDomains_PA  
                 @DomainNamesCount = 0;  
  
            SELECT TOP 1 @ClientID = ClientID  
            FROM   @DomainData  
            WHERE  Domain = @Domain;  
  
            IF @ClientID IS NOT NULL AND @UserID IS NOT NULL  
            BEGIN  
                INSERT INTO dbo.EmailReceiveFromSvcClient  
                      (EmailReceiveFromSvcID, ClientID,  
                       UserID, CompanyID, LinkID)  
                VALUES (@EmailReceiveFromSvcID, @ClientID,  
                        @UserID, 1, NULL);  
            END  
        END  
  
        INSERT INTO @OutputResult VALUES  
          (@EmailReceiveFromSvcID, N'Email inserted/updated successfully');  
        COMMIT TRANSACTION;  
  
    END TRY  
    /* ───────────── Error handling ───────────── */  
    BEGIN CATCH  
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;  
        INSERT INTO @OutputResult VALUES  
          (NULL, N'Error: ' + ERROR_MESSAGE());  
    END CATCH;  
  
ExitWithResult:  
    SELECT '{"svcid": ' +  
           COALESCE(CAST(SvcID AS NVARCHAR(10)), 'null') +  
           ', "message": "' +  
           REPLACE(Message, '"','\"') + '"}' AS Result  
    FROM   @OutputResult;  
END

GO

