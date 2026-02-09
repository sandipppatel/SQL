CREATE TABLE [dbo].[EmailToClientReadFlag] (
    [EmailToClientReadFlagID] INT              IDENTITY (1, 1) NOT NULL,
    [EmailToClientTxnID]      INT              NOT NULL,
    [EmailReadDate]           DATETIME         NULL,
    [CompanyID]               INT              NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmailToClientReadFlag] PRIMARY KEY CLUSTERED ([EmailToClientReadFlagID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailToCandidateReadFlag_EmailToClientTxn] FOREIGN KEY ([EmailToClientTxnID]) REFERENCES [dbo].[EmailToClientTxn] ([EmailToClientTxnID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

