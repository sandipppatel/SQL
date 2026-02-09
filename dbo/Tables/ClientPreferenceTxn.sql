CREATE TABLE [dbo].[ClientPreferenceTxn] (
    [ClientPreferenceTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]              INT              NOT NULL,
    [KeyText]               VARCHAR (50)     NOT NULL,
    [ValueText]             NVARCHAR (MAX)   NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientPreferenceTxn] PRIMARY KEY CLUSTERED ([ClientPreferenceTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientPreferenceTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

