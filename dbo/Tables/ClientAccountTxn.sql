CREATE TABLE [dbo].[ClientAccountTxn] (
    [ClientAccountTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [EmployerStatusID]   INT              NOT NULL,
    [ClientID]           INT              NOT NULL,
    [Reason]             VARCHAR (500)    NULL,
    [CreatedBy]          INT              NOT NULL,
    [CreatedDate]        DATETIME         NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientAccountTxn] PRIMARY KEY CLUSTERED ([ClientAccountTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientAccountTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientAccountTxn_EmployerStatusMaster] FOREIGN KEY ([EmployerStatusID]) REFERENCES [dbo].[EmployerStatusMaster] ([EmployerStatusID])
);


GO

