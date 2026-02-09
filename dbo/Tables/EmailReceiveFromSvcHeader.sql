CREATE TABLE [dbo].[EmailReceiveFromSvcHeader] (
    [EmailReceiveFromSvcHeaderID] INT              IDENTITY (1, 1) NOT NULL,
    [InternalExchangeMessageID]   VARCHAR (MAX)    NULL,
    [MessageID]                   VARCHAR (MAX)    NULL,
    [Synced]                      BIT              CONSTRAINT [DF_EmailReceiveFromSvcHeader_Synced] DEFAULT ((0)) NULL,
    [SyncedOn]                    DATETIME         NULL,
    [ErrorText]                   NVARCHAR (MAX)   NULL,
    [AcceptingMailboxId]          UNIQUEIDENTIFIER NULL,
    [HasAttachments]              BIT              CONSTRAINT [DF_EmailReceiveFromSvcHeader_HasAttachments] DEFAULT ((0)) NULL,
    [EmailRecordCreatedOn]        DATETIME         NULL,
    [CreatedOn]                   DATETIME         NULL,
    [EmailReceiveFromSvcID]       INT              NULL,
    [RequestID]                   INT              NULL,
    [SourceID]                    TINYINT          CONSTRAINT [DF_EmailReceiveFromSvcHeader_SourceID] DEFAULT ((1)) NULL,
    CONSTRAINT [PK_EmailReceiveFromSvcHeader] PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcHeaderID] ASC) WITH (FILLFACTOR = 90)
);


GO

