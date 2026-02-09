CREATE TABLE [dbo].[ClientJobTitleTxn] (
    [ClientJobTitleTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [JobTitleID]          INT              NOT NULL,
    [ClientID]            INT              NOT NULL,
    [CompanyID]           TINYINT          NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientJobTitleTxn] PRIMARY KEY CLUSTERED ([ClientJobTitleTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientJobTitleTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientJobTitleTxn_JobTitleMaster] FOREIGN KEY ([JobTitleID]) REFERENCES [dbo].[JobTitleMaster] ([JobTitleID])
);


GO

