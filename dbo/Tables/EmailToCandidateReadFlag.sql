CREATE TABLE [dbo].[EmailToCandidateReadFlag] (
    [EmailToCandidateReadFlagID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToCandidateTxnID]      INT              NOT NULL,
    [EmailReadDate]              DATETIME         NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_EmailToCandidateReadFlag_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmailToCandidateReadFlag] PRIMARY KEY CLUSTERED ([EmailToCandidateReadFlagID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailToCandidateReadFlag_EmailToCandidateTxn] FOREIGN KEY ([EmailToCandidateTxnID]) REFERENCES [dbo].[EmailToCandidateTxn] ([EmailToCandidateTxnID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

CREATE NONCLUSTERED INDEX [IX_EmailToCandidateReadFlag_EmailToCandidateTxnID]
    ON [dbo].[EmailToCandidateReadFlag]([EmailToCandidateTxnID] ASC)
    INCLUDE([EmailReadDate]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

