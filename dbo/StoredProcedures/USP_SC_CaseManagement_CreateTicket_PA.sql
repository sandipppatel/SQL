/*═════════════════════════════════════════════════════════════════════
  dbo.USP_SC_CaseManagement_CreateTicket_PA   – header-only wrapper
═════════════════════════════════════════════════════════════════════*/
CREATE PROCEDURE [dbo].[USP_SC_CaseManagement_CreateTicket_PA]
        @ClientID           INT ,
        @CategoryID         INT ,
        @Priority           NVARCHAR(255) = N'Medium',
        @TicketFor          NVARCHAR(255) = N'Request from email',  -- ← default & ignored
        @RequestType        NVARCHAR(255),
        @Subject            NVARCHAR(255),
        @MonitoredEmail     NVARCHAR(255),
        @SenderEmail        NVARCHAR(255),
        @DueDate            DATETIME      = NULL,
        @Note               NVARCHAR(MAX) = NULL,
        @NoteTypeID         INT           = 274,      -- “Internal note”
        @InternetMessageID  NVARCHAR(255),

        @EmailToRaw         NVARCHAR(MAX) = NULL,     -- raw Graph headers
        @EmailCcRaw         NVARCHAR(MAX) = NULL,
        @IsMonitoredInDL    BIT           = 0,

        @Status             NVARCHAR(255) = N'New',

        @DynamicFieldsJson   NVARCHAR(MAX) = NULL,
        @FileAttachmentsJson NVARCHAR(MAX) = NULL,
		        /* NEW: control e-mail sending and template */
        @SendAckEmail        BIT           = 1,
        @AckTemplateTxnID    INT           = 1745,   -- if your mail SP needs a template id
        @Debug               BIT           = 1      -- 1 = PRINT debug lines
AS
BEGIN
    SET NOCOUNT ON;
	-----------------------------------------------------------------
-- Apply built-in defaults when the caller passes NULL or blanks
-----------------------------------------------------------------
IF @Priority IS NULL OR LTRIM(RTRIM(@Priority)) = ''
    SET @Priority = N'Medium';

IF @Status IS NULL OR LTRIM(RTRIM(@Status)) = ''
    SET @Status   = N'New';


    /*──────────────────────── 0 ▍Result holder ─────────────────────*/
    DECLARE @Result TABLE
    ( RequestID INT ,
      Message   NVARCHAR(MAX) ,
      AssignedToEmail NVARCHAR(255) ,
      CCEmailOut      NVARCHAR(MAX) );

    /*──────────────────────── local vars (unchanged) ───────────────*/
    DECLARE
        @HeaderID         INT           = NULL,
        @RequestID        INT           = NULL,
        @PriorityID       INT,
        @StatusID         INT,
        @StageID          INT,
        @EntityID         INT,
        @RequestTypeID    INT,

        @AssignedToIDs    NVARCHAR(MAX),
        @AssignedToEmail  NVARCHAR(255) = N'',
        @AssignedToName   NVARCHAR(255) = N'',

        @CCEmail          NVARCHAR(MAX) = N'',
        @FullCCEmail      NVARCHAR(MAX) = N'',        -- NEW – un-truncated
        @CreatedByID      INT,
        @OwnerShipID      INT,
        @CreatedByName    NVARCHAR(255),
        @OwnerShipName    NVARCHAR(255),
        @CandidateID      INT           = NULL,
        @CompanyID        TINYINT       = 4;

/*──────────────────────── 1 ▍De-duplication header lookup ─────────*/
    SELECT TOP (1)
           @HeaderID  = EmailReceiveFromSvcHeaderID,
           @RequestID = RequestID
    FROM dbo.EmailReceiveFromSvcHeader WITH (UPDLOCK, HOLDLOCK)
    WHERE InternalExchangeMessageID = @InternetMessageID;

    IF @RequestID IS NOT NULL
    BEGIN
        INSERT INTO @Result VALUES
              (@RequestID, N'Duplicate – ticket already exists.', NULL, NULL);
        SELECT * FROM @Result;
        RETURN;
    END

/*────────────────── 2 ▍decide ticket owner & CC list ──────────────*/
    IF @EmailToRaw IS NULL SET @EmailToRaw = '';
    IF @EmailCcRaw IS NULL SET @EmailCcRaw = '';

    DECLARE @Rangam TABLE(
        Email NVARCHAR(255) PRIMARY KEY,
        IsTo  BIT,
        IsCc  BIT
    );

	INSERT INTO @Rangam (Email, IsTo, IsCc)
SELECT  Email,
        MAX(IsTo) AS IsTo,
        MAX(IsCc) AS IsCc
FROM (
        SELECT LOWER(TRIM(value)) AS Email,
               CASE WHEN src='TO' THEN 1 ELSE 0 END AS IsTo,
               CASE WHEN src='CC' THEN 1 ELSE 0 END AS IsCc
        FROM ( SELECT value, 'TO' AS src FROM STRING_SPLIT(@EmailToRaw,';')
               UNION ALL
               SELECT value, 'CC' FROM STRING_SPLIT(@EmailCcRaw,';')
             ) q
        WHERE LOWER(value) LIKE '%@rangam.com'
) x
GROUP BY Email;


--    INSERT INTO @Rangam (Email,IsTo,IsCc)
--    SELECT LOWER(TRIM(value)),
--           CASE WHEN src='TO' THEN 1 ELSE 0 END,
--           CASE WHEN src='CC' THEN 1 ELSE 0 END
--    FROM (
--        SELECT value,'TO' AS src FROM STRING_SPLIT(@EmailToRaw,';')
--        UNION ALL
--        SELECT value,'CC'       FROM STRING_SPLIT(@EmailCcRaw,';')
--    ) a
--    WHERE LOWER(value) LIKE '%@rangam.com';

    DECLARE
        @MonLower   NVARCHAR(255) = LOWER(@MonitoredEmail),
        @OwnerEmail NVARCHAR(255);

    /* a) monitored in TO */
    IF EXISTS (SELECT 1 FROM @Rangam WHERE Email=@MonLower AND IsTo=1)
        SET @OwnerEmail = @MonLower;
    /* b) monitored in CC */
    ELSE IF EXISTS (SELECT 1 FROM @Rangam WHERE Email=@MonLower AND IsCc=1)
    BEGIN
        SELECT TOP (1) @OwnerEmail = Email FROM @Rangam WHERE IsTo=1 ORDER BY Email;
        IF @OwnerEmail IS NULL SET @OwnerEmail = @MonLower;
    END
    /* c) invisible → DL? */
    ELSE
    BEGIN
        IF @IsMonitoredInDL = 1
            SET @OwnerEmail = @MonLower;
        ELSE
        BEGIN
            INSERT INTO @Result VALUES
              (NULL, N'Skipped – monitored address was Bcc only.', NULL, NULL);
            SELECT * FROM @Result;
            RETURN;
        END
    END

/* 2B ▍creator / owner IDs (same person for now) */
    SELECT
        @OwnerShipID   = UM.UserID,
        @OwnerShipName = UM.DisplayUserName
    FROM TalentArbor.dbo.UserMaster AS UM
    WHERE UM.UserEmail = @OwnerEmail
      AND UM.IsActive  = 1;

    IF @OwnerShipID IS NULL
    BEGIN
        INSERT INTO @Result VALUES
             (NULL, N'Skipped – owner '+@OwnerEmail+' not an active user.', NULL, NULL);
        SELECT * FROM @Result;
        RETURN;
    END

    SET @CreatedByID   = @OwnerShipID;
    SET @CreatedByName = @OwnerShipName;

    /* assignment tokens */
    SET @AssignedToIDs   = CONVERT(NVARCHAR(50),@OwnerShipID);
    SET @AssignedToEmail = @OwnerEmail;
    SET @AssignedToName  = @OwnerShipName;

    /* CC = every other Rangam address */
    SELECT @CCEmail = STRING_AGG(Email,',')
    FROM   @Rangam
    WHERE  Email <> @OwnerEmail;

/*──────────────────────── 3 ▍Standard-field IDs ───────────────────*/
    SELECT @PriorityID = MasterListID
    FROM   dbo.CaseManagementMasterList
    WHERE  Name='Priority'  AND Value=@Priority
      AND  IsActive=1 AND CaseManagementTicketCategoryMasterID=@CategoryID;

    SELECT @StatusID = MasterListID
    FROM   dbo.CaseManagementMasterList
    WHERE  Name='Status' AND Value=@Status
      AND  IsActive=1 AND CaseManagementTicketCategoryMasterID=@CategoryID;

    SELECT TOP (1) @StageID = MasterListID
    FROM   dbo.CaseManagementMasterList
    WHERE  Name='Stages' AND Value='Recognize Request'
      AND  IsActive=1 AND CaseManagementTicketCategoryMasterID=@CategoryID
    ORDER  BY SortOrder,MasterListID;

    IF @PriorityID IS NULL OR @StatusID IS NULL OR @StageID IS NULL
    BEGIN
        INSERT INTO @Result VALUES
              (NULL,N'Invalid Priority / Status / Stage for the given category.',NULL,NULL);
        SELECT * FROM @Result;
        RETURN;
    END

    /*──────────────── 4 ▍Entity / Request-Type  (*updated*) ───────*/
    /* 4A – find the single EntityID for **Request from email**     */
    SELECT TOP (1) @EntityID = MasterListID
    FROM   dbo.CaseManagementMasterList
    WHERE  Name = N'Entity'
      AND  Value = N'Request from email'
      AND  IsActive = 1
      AND  CaseManagementTicketCategoryMasterID = @CategoryID;

    IF @EntityID IS NULL
    BEGIN
        INSERT INTO @Result VALUES
              (NULL,N'Entity “Request from email” not configured for this category.',NULL,NULL);
        SELECT * FROM @Result;
        RETURN;
    END

    /* 4B – Request-Type must belong to that entity */
-- 4B ▍validate Request-Type *inside* “Request from email”
    SELECT TOP (1) @RequestTypeID = RequestTypeID
    FROM   dbo.CaseManagementRequestType
    WHERE  EntityID = @EntityID
      AND  Name     = @RequestType
      AND  IsActive = 1
      AND (@ClientID IS NULL OR ClientID = @ClientID);

    IF @RequestTypeID IS NULL
    BEGIN
        INSERT INTO @Result VALUES
        (   NULL ,
            N'Request Type "' + ISNULL(@RequestType,N'(NULL)') +
            N'" not found / inactive for "Request from email".' ,
            NULL , NULL );
        SELECT * FROM @Result;
        RETURN;
    END

    /*──────────────── 5 ▍trim CC to 100 for SaveCase ──────────────*/
    SET @FullCCEmail = @CCEmail;                 -- cache everything
    IF LEN(@CCEmail) > 100
        SET @CCEmail = LEFT(@CCEmail,100);       -- SaveCase limit

    /*──────────────────────── 6 ▍Candidate by SenderEmail ─────────────*/
    IF @SenderEmail IS NOT NULL
        SELECT @CandidateID = CandidateID
        FROM   dbo.CandidateMaster
        WHERE  Email=@SenderEmail;

/*──────────────────────── 7 ▍Save the Case  (main SP) ─────────────*/
    DECLARE @tmp TABLE (rid INT);

    INSERT INTO @tmp
    EXEC dbo.Usp_SC_CaseManagement_SaveCase
         @ClientID         = @ClientID,
         @RequestID        = 0,
         @CategoryID       = @CategoryID,
         @RequestTypeID    = @RequestTypeID,
         @EntityID         = @EntityID,
         @PriorityID       = @PriorityID,
         @StagesID         = @StageID,
         @StatusID         = @StatusID,
         @CreatedByID      = @CreatedByID,
         @OwnerShipID      = @OwnerShipID,
         @CC               = @CCEmail,
         @DueDate          = @DueDate,
         @CandidateID      = @CandidateID,
         @Note             = @Note,
         @NoteTypeID       = @NoteTypeID,
         @AssignedToIDs    = @AssignedToIDs,
         @CandidateName    = NULL,
         @OwnerShipName    = @OwnerShipName,
         @CreatedByName    = @CreatedByName,
         @AssignedToName   = @AssignedToName,
         @RequestFrom      = N'Automated',
         @CompanyID        = @CompanyID;

    SELECT TOP (1) @RequestID = rid FROM @tmp WHERE rid IS NOT NULL;
	IF @Debug = 1
	PRINT 'DEBUG: RequestID obtained from main case creation: ' + ISNULL(CONVERT(NVARCHAR(20), @RequestID), 'NULL');

    IF @RequestID IS NULL
    BEGIN
        INSERT INTO @Result VALUES (NULL,N'Case could not be created.',NULL,NULL);
        SELECT * FROM @Result;
        RETURN;
    END



/*──────────────────────── 8 ▍Dynamic-field values ────────────────*/
IF @DynamicFieldsJson IS NOT NULL
   AND ISJSON(@DynamicFieldsJson) = 1
   AND EXISTS (SELECT 1 FROM OPENJSON(@DynamicFieldsJson))
BEGIN
    DECLARE
        @KeyID INT ,
        @Val   NVARCHAR(MAX),
        @ReturnID INT;

    DECLARE curFields CURSOR FAST_FORWARD FOR
        SELECT  TRY_CAST(JSON_VALUE(j.value,'$.Key') AS INT)  ,
                JSON_VALUE(j.value,'$.Value')
        FROM    OPENJSON(@DynamicFieldsJson) j;

    OPEN  curFields;
    FETCH NEXT FROM curFields INTO @KeyID , @Val;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF @KeyID IS NOT NULL
        BEGIN
            BEGIN TRY
                /* Capture the output of SaveCaseDetail into a variable */
                DECLARE @Output TABLE (RequestDetailID INT);
                INSERT INTO @Output (RequestDetailID)
                EXEC dbo.Usp_SC_CaseManagement_SaveCaseDetail
                     @RequestID = @RequestID ,
                     @Key       = @KeyID    ,
                     @Value     = @Val      ,
                     @CreatedBy = @CreatedByID ,
                     @File      = NULL
                
                /* Optional: Store the returned ID for debugging or logging */
                SELECT @ReturnID = RequestDetailID FROM @Output;
				IF @Debug = 1
                PRINT 'Successfully called SaveCaseDetail for KeyID: ' + CAST(@KeyID AS NVARCHAR(10)) + 
                      ', Returned ID: ' + ISNULL(CAST(@ReturnID AS NVARCHAR(10)), 'NULL');
            END TRY
            BEGIN CATCH
			    IF @Debug = 1
				BEGIN
                DECLARE @Err NVARCHAR(4000) = ERROR_MESSAGE();
                PRINT 'SaveCaseDetail failed: Key=' + CONVERT(varchar(10),@KeyID) +
                      '  Value=' + LEFT(@Val,200) +
                      '  -> ' + @Err;
				END
            END CATCH
        END

        FETCH NEXT FROM curFields INTO @KeyID , @Val;
    END

    CLOSE curFields;
    DEALLOCATE curFields;
END



/*──────────────────────── 9 ▍File attachments (unchanged) ────────*/
    IF @FileAttachmentsJson IS NOT NULL
       AND ISJSON(@FileAttachmentsJson)=1
       AND EXISTS (SELECT 1 FROM OPENJSON(@FileAttachmentsJson))
    BEGIN
        DECLARE
            @AttachName NVARCHAR(255),
            @Base64     NVARCHAR(MAX),
            @FileBlob   VARBINARY(MAX);

        DECLARE curFiles CURSOR FAST_FORWARD FOR
            SELECT  JSON_VALUE(j.value,'$.AttachmentName'),
                    JSON_VALUE(j.value,'$.Base64')
            FROM    OPENJSON(@FileAttachmentsJson) j;

        OPEN curFiles;
        FETCH NEXT FROM curFiles INTO @AttachName,@Base64;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF @AttachName IS NOT NULL AND @Base64 IS NOT NULL
            BEGIN
                SET @FileBlob = CAST('' AS XML).value
                                ('xs:base64Binary(sql:variable("@Base64"))',
                                 'VARBINARY(MAX)');

                EXEC dbo.Usp_SC_CaseManagement_SaveCaseDetail
                     @RequestID=@RequestID,
                     @Key      =9999,
                     @Value    =@AttachName,
                     @CreatedBy=@CreatedByID,
                     @File     =@FileBlob
				
            END
            FETCH NEXT FROM curFiles INTO @AttachName,@Base64;
        END
        CLOSE curFiles; DEALLOCATE curFiles;
    END

/*──────────────────────── 9 ▍Header row – link email ⇆ ticket ────*/
    IF @HeaderID IS NULL
        INSERT INTO dbo.EmailReceiveFromSvcHeader
              (InternalExchangeMessageID,HasAttachments,Synced,SyncedOn,CreatedOn,RequestID)
        VALUES (@InternetMessageID,
                0,1,GETDATE(),GETDATE(),@RequestID);
    ELSE
        UPDATE dbo.EmailReceiveFromSvcHeader
        SET    RequestID=@RequestID,Synced=1,SyncedOn=GETDATE()
        WHERE  EmailReceiveFromSvcHeaderID=@HeaderID;




/*──────────────────────── 10 ▍ACKNOWLEDGEMENT E‑MAIL (HTML) ───────*/
IF @SendAckEmail = 1
   AND @SenderEmail IS NOT NULL        -- we know where to send
BEGIN TRY
    /* 10A ▍Subject & dynamic tokens */
    DECLARE @AckSubject NVARCHAR(500) =
        N'TalentArbor – Your request ' + CONVERT(NVARCHAR(20),@RequestID) + N' has been received';

    /* 10B ▍Build the HTML body (your big template) */
    DECLARE @AckBody NVARCHAR(MAX);

    SET @AckBody = N'
<meta http-equiv="Content-Type" content="text/html; charset=us-ascii">
<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/4.7.0/css/font-awesome.min.css" rel="stylesheet" />
<style type="text/css">@import url(''https://fonts.googleapis.com/css2?family=Poppins:wght@400&display=swap'');          #outlook a {             padding: 0;         }          .ReadMsgBody {             width: 100%;         }          .ExternalClass {             width: 100%;         }              .ExternalClass, .ExternalClass p, .ExternalClass span, .ExternalClass font, .ExternalClass td, .ExternalClass div {                 line-height: 100%;             }          body, table, td, p, a, li, blockquote {             -webkit-text-size-adjust: 100%;             -ms-text-size-adjust: 100%;         }          .mailtable {             width: 100%;             background-color: #fff;             border: 2px solid #dfdfdf;             border-radius: 8px;             overflow: hidden;             font-family: ''Poppins'',Arial,sans-serif;    padding:10px;         }              .mailtable tr, .mailtable td, .general tr, .general td {                 padding: 5px 15px;             }          table, td {             mso-table-lspace: 0pt;             mso-table-rspace: 0pt;         }          img {             -ms-interpolation-mode: bicubic;         }          body {             margin: 0;             padding: 0;         }          img {             border: 0;             height: auto;             line-height: 100%;             outline: none;             text-decoration: none;         }           body, #bodyTable, #bodyCell {             height: 100% !important;             margin: 0;             padding: 0;             width: 100% !important;         }          #bodyCell {             padding: 20px;         }          #templateContainer {             width: 600px;             background: #F4F4F4;         }          body, #bodyTable {             background-color: #fff;         }          #bodyCell {             border-top: 0px;         }          #templateContainer {             border: 0px;         }          #templatePreheader {             background-color: #fff;             border-bottom: 1px solid #c85000;         }          .preheaderContent {             color: #808080;             font-family: ''Poppins'',Arial,sans-serif;             font-size: 10px;             line-height: 125%;             text-align: left;         }              .preheaderContent a:link, .preheaderContent a:visited, /* Yahoo! Mail Override */ .preheaderContent a .yshortcuts {                 color: #606060;                 font-weight: normal;                 text-decoration: underline;             }          #templateHeader {             background-color: #fff;             /*border-top: 1px solid #FFFFFF;             border-bottom: 1px solid #CCCCCC;*/         }          .headerContent {             color: #505050;             font-family: ''Poppins'',Arial,sans-serif;             font-size: 20px;             font-weight: bold;             line-height: 100%;             padding-top: 0;             padding-right: 0;             padding-bottom: 0;             padding-left: 0;             text-align: left;             vertical-align: middle;         }              .headerContent a:link, .headerContent a:visited, /* Yahoo! Mail Override */ .headerContent a .yshortcuts /* Yahoo! Mail Override */ {                 color: #EB4102;                 font-weight: normal;                 text-decoration: underline;             }          #headerImage {             height: auto;             max-width: 600px;         }          #templateBody {             background-color: #fff;             border-top: 1px solid #FFFFFF;             border-bottom: 1px solid #c85000;         }          .bodyContent {             color: #505050;             font-family: ''Poppins'',Arial,sans-serif;             font-size: 13px;             line-height: 125%;             padding-top: 10px;             padding-bottom: 5px;             text-align: left;         }              .bodyContent a:link, .bodyContent a:visited, /* Yahoo! Mail Override */ .bodyContent a .yshortcuts /* Yahoo! Mail Override */ {                 color: #EB4102;                 font-weight: normal;                 text-decoration: underline;             }              .bodyContent img {                 display: inline;                 height: auto;                 max-width: 560px;             }          #templateFooter {             /* background-color: #fff;             border-top: 1px solid #FFFFFF;*/         }          .footerContent {             color: #808080;             font-family: ''Poppins'',Arial,sans-serif;             font-size: 15px;             line-height: 150%;             padding-top: 10px;             padding-bottom: 10px;             text-align: left; padding-left: 121px;         }              .footerContent a:link, .footerContent a:visited, /* Yahoo! Mail Override */ .footerContent a .yshortcuts, .footerContent a span /* Yahoo! Mail Override */ {                 color: #606060;                 font-weight: normal;                 text-decoration: underline;             }          @media only screen and (max-width: 480px) {             body, table, td, p, a, li, blockquote {                 -webkit-text-size-adjust: none !important;             }              body {                 width: 100% !important;                 min-width: 100% !important;             }              #bodyCell {                 padding: 10px !important;             }              #templateContainer {                 max-width: 600px !important;                 width: 100% !important;             }              /* Hide the template preheader to save space */             #headerImage {                 height: auto !important;                 max-width: 600px !important;                 width: 100% !important;             }              .headerContent {                 font-size: 20px !important;                 line-height: 125% !important;             }              .bodyContent {                 font-size: 20px !important;                 line-height: 125% !important;             }              .footerContent {                 font-size: 14px !important;                 line-height: 115% !important;             }                  .footerContent a {                     display: block !important;                 }             /* Place footer social and utility links on their own lines, for easier access */         }

</style>
<center>
<table align="center" border="0" cellpadding="0" cellspacing="0" id="bodyTable" width="100%">
<tbody>
<tr>
<td align="center" id="bodyCell" valign="top">
<!-- BEGIN TEMPLATE // -->
<table border="0" cellpadding="0" cellspacing="0" id="templateContainer">
<tbody>
<tr>
<td style="padding: 12.25pt;">
<table border="0" cellpadding="0" cellspacing="0" class="mailtable" role="presentation" style="width: 100%;padding: 10pt 0pt;">
<tbody>
<tr style="height:30px;">
<td class="logo__img" style="padding-top:12px;margin-left:-6px;">
<img alt="TalentArbor Logo" style="margin-left:-6px;" src="https://talentarbor.uatrangamgroup.com/mail-images/logo.png" />
</td>
<td style="float: right;">&nbsp;</td>
</tr>
<tr>
<td>
<table border="0" cellpadding="0" cellspacing="0" id="templateBody" width="100%">
<tbody>
<tr>
<td class="bodyContent" style="padding: 0px;" valign="top">
<div style=" color: #696e7a; margin-top: 10px; padding: 0px 0px;">
<p style="margin: 5px 0px 20px 0px; font-weight: 600; font-size: 20px; color: #0d0e38;">We have received your message!</p>
<p style="margin: 25px 0px 0px 0px; color: #55627b; line-height:25px; ">Hello,</p>
<p style="margin: 25px 0px 0px 0px; color: #55627b; line-height:25px; ">
Thank you for submitting your request! We are happy to help.<br />
A RangamWorks team member will contact you soon.
</p>
<p style="margin:17px 0px; color: #55627b; line-height: 25px;">Here are the details we received from you:</p>
<p style=" color:#55627b;  line-height: 25px;">
Request Id: <b>{{RequestID}}</b><br />
Request Created By: <b>{{CreatedByName}}, {{SenderEmail}}</b><br />
Type of Request: <b>{{RequestType}}</b><br />
Preferred Communication Method: <b>{{PrefComm}}</b><br />
Message: <b>{{Message}}</b>
</p>
</div>
</td>
</tr>
</tbody>
</table>
</td>
</tr>
</tbody>
</table>
</td>
</tr>
<tr>
<td class="wrapper footerContent" style="padding:10px;">
<table border="0" cellpadding="0" cellspacing="0" role="presentation" style="padding-top: 0;padding-left: 12pt;padding-right: 12pt;">
<tbody>
<tr>
<td style="padding-top: 0px;">
<p style="color: #55627B; margin: 0px 0px;font-size:15px;font-weight:600; ">
This is an automated message; please do not reply to this email.
</p>
</td>
</tr>
<tr>
<td>
<p style="color: #55627B; margin: 18px 0px;font-size:15px;font-weight:600; ">
If you have questions please <a style="color:#55627B;font-size:15px;font-weight:600;text-decoration:underline;" href="mailto:contact@talentarbor.com">contact us. </a>
</p>
</td>
</tr>
<tr><td><p style="color: #55627B; margin: 8px 0px;font-size:15px;font-weight:600; ">Thank you,</p></td></tr>
<tr><td><p style="color: #55627B; margin: 8px 0px; font-size:15px;font-weight:600;">The Rangam Program Team</p></td></tr>
</tbody>
</table>
</td>
</tr>
<tr style="padding:14px 20px 6px 16px; width: 100%;background:#EEF2FC;">
<td>
<table border="0" cellpadding="0" cellspacing="0" role="presentation" style="width: 100%;padding: 1rem;">
<tbody>
<tr>
<td align="center" valign="top">
<!-- BEGIN FOOTER // -->
<table border="0" cellpadding="0" cellspacing="0" class="footer-logo-section" id="templateFooter" width="100%">
<tbody>
<tr>
<td style="vertical-align: middle;width: 81%;">
<img alt="TalentArbor Logo" style="float: left;margin-left: -6px;" src="https://talentarbor.uatrangamgroup.com/mail-images/Logo.png" />
</td>
<td style="padding-right:5px"><a target="_blank" href="https://www.facebook.com/RangamInc/"><img alt="Facebook icon" class="img-fluid" src="https://talentarbor.uatrangamgroup.com/mail-images/facebook-icon.png" /> </a></td>
<td style="padding-right:5px"><a target="_blank" href="https://twitter.com/Rangam_inc"><img alt="Twitter icon" class="img-fluid" src="https://talentarbor.uatrangamgroup.com/mail-images/twitter-icon.png" /> </a></td>
<td style="padding-right:5px"><a target="_blank" href="https://www.linkedin.com/company/rangam-inc/"><img alt="linkedin icon" class="img-fluid" src="https://talentarbor.uatrangamgroup.com/mail-images/linkedin-icon.png" /> </a></td>
</tr>
</tbody>
</table>
<!-- // END FOOTER -->
</td>
</tr>
<tr>
<td class="footerContent" style="padding-left:0;" valign="top">
<table border="0" cellpadding="0" cellspacing="0" style="color: #000;width:100%;">
<tbody>
<tr>
<td align="left" class="footerContent" style="padding-left:9px;" valign="top">
<a style="text-decoration: none; color: #000;font-weight:600;" href="https://talentarbor.uatrangamgroup.com/privacy-policy">Privacy Policy </a>
</td>
<td align="left" class="footerContent" valign="top">
<a style="text-decoration: none; color: #000;font-weight:600;" href="https://talentarbor.uatrangamgroup.com/terms-of-use">Terms of Use </a>
</td>
<td align="left" class="footerContent" valign="top">
<a style="text-decoration: none; color: #000;font-weight:600;" href="https://talentarbor.uatrangamgroup.com/contact-us">Contact Us </a>
</td>
</tr>
</tbody>
</table>
</td>
</tr>
</tbody>
</table>
</td>
</tr>
</tbody>
</table>
</td>
</tr>
</tbody>
</table>
</center>';

    /* 10C ▍Replace tokens in HTML (optional – adjust to your field names) */
    DECLARE @PrefComm NVARCHAR(100) = N'Email';    -- or query from detail if needed
    DECLARE @MsgVal  NVARCHAR(MAX) = N'';          -- same: pull Key=Message if stored

    --SELECT @MsgVal =
    --       (SELECT TOP(1) Value FROM CaseManagementRequestDetail
    --         WHERE RequestID = @RequestID AND [Key] = 2654);  -- Message control Key
	SELECT @MsgVal=[Value] FROM CaseManagementRequestDetail WHERE RequestID=@RequestID and [Key] in (
	select RequestTypeControlID from CaseManagementRequestTypeControl where RequestTypeTitleID in 
	(select RequestTypeTitleID from CaseManagementRequestTypeTitle where RequestTypeID in 
	(select RequestTypeID from CaseManagementRequestType where RequestTypeID=@RequestTypeID and EntityID in 
	(select EntityID from CaseManagementRequest where RequestID=@RequestID)))
	and [Label]='message')

    SET @AckBody = REPLACE(@AckBody, '{{RequestID}}', Isnull(CONVERT(NVARCHAR(20),@RequestID),''));
    SET @AckBody = REPLACE(@AckBody, '{{CreatedByName}}', Isnull(@CreatedByName,''));
    SET @AckBody = REPLACE(@AckBody, '{{SenderEmail}}', Isnull(@SenderEmail,''));
    SET @AckBody = REPLACE(@AckBody, '{{RequestType}}', Isnull(@RequestType,''));
    SET @AckBody = REPLACE(@AckBody, '{{PrefComm}}', Isnull(@PrefComm,''));
    SET @AckBody = REPLACE(@AckBody, '{{Message}}', ISNULL(@MsgVal,'N/A'));

    /* 10D ▍Feed the table type, call the template SP, swallow outputs */
    DECLARE @EmailTemplates TT_SC_EmailTemplateType;

    INSERT INTO @EmailTemplates
        (EmailTo, EmailSubject, EmailBody, CCTo, BCCTo, TenantTemplateTxnID)
    VALUES
        (@SenderEmail, @AckSubject, @AckBody, @CCEmail, NULL, @AckTemplateTxnID);

    /* The SP returns a dataset we don't want Flow to see → capture it */
    --CREATE TABLE #Ignore 
    --(
    --    EmailToCandidateID     INT,
    --    TenantTemplateTxnID    INT,
    --    ForInternalUser        BIT,
    --    ServerName             NVARCHAR(255),
    --    Port                   INT,
    --    IsSSLRequired          BIT,
    --    IsSMTPOrPOP3           BIT,
    --    Email                  NVARCHAR(255),
    --    UserName               NVARCHAR(255),
    --    [Password]             NVARCHAR(255),
    --    EmailTo                NVARCHAR(MAX),
    --    CCTo                   NVARCHAR(MAX),
    --    BCCTo                  NVARCHAR(MAX),
    --    EmailSubject           NVARCHAR(MAX),
    --    EmailBody              NVARCHAR(MAX),
    --    IsModernAuth           BIT
    --);

    --INSERT INTO #Ignore

  
    --DROP TABLE #Ignore;
	
	
    INSERT INTO @Result VALUES
          ( @RequestID ,
            N'Ticket created successfully.' ,
            @AssignedToEmail ,
            NULLIF(@FullCCEmail,'') );
    SELECT * FROM @Result;
	  EXEC dbo.Usp_SC_CaseManagement_Get_PreparedEmailTemplatesForTicket
         @EmailTemplates = @EmailTemplates;
END TRY
BEGIN CATCH
    IF @Debug = 1
    BEGIN
        DECLARE @MailErr NVARCHAR(4000) = ERROR_MESSAGE();
        PRINT 'Ack‑mail failed → ' + @MailErr;
    END
--IF OBJECT_ID('tempdb..#Ignore') IS NOT NULL
--        DROP TABLE #Ignore;


INSERT INTO @Result VALUES
          ( @RequestID ,
            N'Ticket created successfully, but acknowledgment email failed.' ,
            @AssignedToEmail ,
            NULLIF(@FullCCEmail,'') );
SELECT * FROM @Result;

END CATCH
END

GO

