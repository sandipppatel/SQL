CREATE TABLE [dbo].[ClientStatusTxn] (
    [ClientStatusTxnId]    INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]             INT              NOT NULL,
    [ClientStatusMasterId] INT              NOT NULL,
    [Reason]               VARCHAR (1000)   NULL,
    [CreatedDate]          DATETIME         CONSTRAINT [DF_ClientStatusTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]            INT              NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientStatusTxn] PRIMARY KEY CLUSTERED ([ClientStatusTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientStatusTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientStatusTxn_ClientStatusMaster] FOREIGN KEY ([ClientStatusMasterId]) REFERENCES [dbo].[ClientStatusMaster] ([ClientStatusMasterId]),
    CONSTRAINT [FK_ClientStatusTxn_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

