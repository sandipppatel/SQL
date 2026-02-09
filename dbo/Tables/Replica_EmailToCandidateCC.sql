CREATE TABLE [dbo].[Replica_EmailToCandidateCC] (
    [EmailToCandidateCCID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToCandidateID]   INT              NOT NULL,
    [CCTo]                 VARCHAR (MAX)    NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_Replica_EmailToCandidateCC_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToCandidateCCID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fk_Replica_EmailToCandidateCC_EmailToCandidateID] FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[Replica_EmailToCandidate] ([EmailToCandidateID]) ON DELETE CASCADE
);


GO

