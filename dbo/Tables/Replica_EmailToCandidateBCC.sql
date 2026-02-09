CREATE TABLE [dbo].[Replica_EmailToCandidateBCC] (
    [EmailToCandidateBCCID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToCandidateID]    INT              NOT NULL,
    [BCCTo]                 VARCHAR (MAX)    NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_Replica_EmailToCandidateBCC_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToCandidateBCCID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fk_Replica_EmailToCandidateBCC_EmailToCandidateID] FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[Replica_EmailToCandidate] ([EmailToCandidateID]) ON DELETE CASCADE
);


GO

