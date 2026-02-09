CREATE TABLE [dbo].[MailboxSyncStatus] (
    [SyncStatusID]          INT           IDENTITY (1, 1) NOT NULL,
    [SyncItemType]          VARCHAR (50)  NOT NULL,
    [LastSyncDateTime]      DATETIME      NULL,
    [LastSyncDateTime_Text] VARCHAR (100) NULL,
    CONSTRAINT [PK_MailboxSyncStatus] PRIMARY KEY CLUSTERED ([SyncStatusID] ASC) WITH (FILLFACTOR = 90)
);


GO

