CREATE TABLE [dbo].[ClientSubscriptionTxn] (
    [ClientSubscriptionID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]             INT              NOT NULL,
    [ClientName]           NVARCHAR (100)   NOT NULL,
    [SourceId]             INT              NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ClientSubscriptionID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([SourceId]) REFERENCES [dbo].[SourceMaster] ([SourceID]),
    CONSTRAINT [FK__ClientSub__Sourc__1FE1986A] FOREIGN KEY ([SourceId]) REFERENCES [dbo].[SourceMaster] ([SourceID]),
    CONSTRAINT [FK_ClientSubscriptionTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

