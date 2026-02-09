CREATE TABLE [dbo].[EmailReceiveFromSvcClient] (
    [EmailReceiveFromSvcClientID] INT              IDENTITY (1, 1) NOT NULL,
    [EmailReceiveFromSvcID]       INT              NOT NULL,
    [ClientID]                    INT              NOT NULL,
    [UserID]                      INT              NOT NULL,
    [CompanyID]                   INT              NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcClientID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__EmailRece__Client__50E5F592] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT [FK__EmailRece__EmailClient__4FF1D159] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

