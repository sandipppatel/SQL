CREATE TABLE [dbo].[EmailReceiveFromSvcCC] (
    [EmailReceiveFromSvcCCID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailReceiveFromSvcID]   INT              NOT NULL,
    [CCTo]                    VARCHAR (MAX)    NULL,
    [CompanyID]               TINYINT          CONSTRAINT [DF_EmailReceiveFromSvcCC_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcCCID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__EmailRece__Email__3AF6B473] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

CREATE NONCLUSTERED INDEX [IX_EmailReceiveFromSvcCC_EmailReceiveFromSvcID]
    ON [dbo].[EmailReceiveFromSvcCC]([EmailReceiveFromSvcID] DESC)
    INCLUDE([CCTo], [EmailReceiveFromSvcCCID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

