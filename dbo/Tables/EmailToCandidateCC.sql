CREATE TABLE [dbo].[EmailToCandidateCC] (
    [EmailToCandidateCCID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToCandidateID]   INT              NOT NULL,
    [CCTo]                 VARCHAR (MAX)    NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_EmailToCandidateCC_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToCandidateCCID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[EmailToCandidate] ([EmailToCandidateID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

CREATE NONCLUSTERED INDEX [IX_EmailToCandidateCC_EmailToCandidateID]
    ON [dbo].[EmailToCandidateCC]([EmailToCandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

