CREATE TABLE [dbo].[EmailToCandidateBCC] (
    [EmailToCandidateBCCID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToCandidateID]    INT              NOT NULL,
    [BCCTo]                 VARCHAR (MAX)    NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_EmailToCandidateBCC_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToCandidateBCCID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[EmailToCandidate] ([EmailToCandidateID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

CREATE NONCLUSTERED INDEX [IX_EmailToCandidateBCC_EmailToCandidateID]
    ON [dbo].[EmailToCandidateBCC]([EmailToCandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

