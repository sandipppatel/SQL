CREATE TABLE [dbo].[UserEmailSyncTxn] (
    [UserEmailSyncID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]          INT              NULL,
    [IsEmailSync]     BIT              NULL,
    [AzureUserID]     UNIQUEIDENTIFIER NULL,
    [CreatedDate]     DATETIME         NULL,
    [CreatedBy]       INT              NULL,
    [ModifiedDate]    DATETIME         NULL,
    [ModifiedBy]      INT              NULL,
    CONSTRAINT [PK_UserEmailSyncTxn] PRIMARY KEY CLUSTERED ([UserEmailSyncID] ASC),
    CONSTRAINT [FK_UserEmailSyncTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

 
CREATE TRIGGER [dbo].[trg_EmailSyncWebhook] 
ON [dbo].[UserEmailSyncTxn]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @UserID INT, @OldValue BIT, @NewValue BIT;
    DECLARE @Email VARCHAR(255) = '', @Checkbox NVARCHAR(10) = '';
    DECLARE @curlCmd VARCHAR(8000), @json VARCHAR(2000), @escapedJson    varchar(4000);
    DECLARE @WebhookUrl VARCHAR(4000);

    -- Webhook URL
    SET @WebhookUrl = 'https://prod-89.westus.logic.azure.com:443/workflows/d1b65b29caba4a639fea8dc40572bf18/triggers/manual/paths/invoke?api-version=2016-06-01&sp=%2Ftriggers%2Fmanual%2Frun&sv=1.0&sig=FguFSnzxEBAr2jmHPZFN_aUYX26HvQC0N-IFOIa_YJg';
	SET @WebhookUrl = 'https://prod-89.westus.logic.azure.com:443/workflows/d1b65b29caba4a639fea8dc40572bf18/triggers/manual/paths/invoke?api-version=2016-06-01&sp=%2Ftriggers%2Fmanual%2Frun&sv=1.0&sig=FguFSnzxEBAr2jmHPZFN_aUYX26HvQC0N-IFOIa_YJg';
    -- Only process rows where IsEmailSync changed
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN deleted d ON i.UserID = d.UserID
        WHERE i.IsEmailSync <> d.IsEmailSync
    )
    BEGIN
        -- Get new and old values
        Select @NewValue = IsEmailSync, @UserID = UserID from inserted;
        Select @OldValue = IsEmailSync from deleted;

        -- Get email from FromEmailMaster
        SELECT @Email = Email
        FROM dbo.FromEmailMaster WITH(NOLOCK)
        WHERE UserID = @UserID AND IsPersonalEmail = 1;

        -- Set checkbox value
        SET @Checkbox = CASE WHEN @NewValue = 1 THEN 'yes' ELSE 'no' END;

        -- Construct JSON payload
  --      SET @json = '{"EmailId": "' + @Email + '", "Checkbox": "' + @Checkbox + '"}';

		--Select @json
  --      -- Construct cURL command
  --      SET @curlCmd = N'curl -X POST -H "Content-Type: application/json" -d "' + @json + '" "' + @WebhookUrl + '"';

		--Select @curlCmd
		 
  --      -- Convert @curlCmd to varchar
     --EXEC xp_cmdshell @curlCmd;  -- Convert NVARCHAR to VARCHAR


		SELECT @json =
            (SELECT @Email    AS EmailId,
                    @Checkbox AS Checkbox
             FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
 
        /* Escape " and \ so cmd.exe keeps them */
        SET @escapedJson = REPLACE(REPLACE(@json,  N'\', N'\\'), N'"', N'\"');
 
        SET @curlCmd =
              N'curl -s -X POST "' + @WebhookUrl + N'"'
            + N' -H "Content-Type: application/json"'
            + N' --data "' + @escapedJson + N'"';
 

		--Select @curlCmd
		EXEC master..xp_cmdshell @curlCmd,no_output;

    END
END;

GO

