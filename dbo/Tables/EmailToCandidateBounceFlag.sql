CREATE TABLE [dbo].[EmailToCandidateBounceFlag] (
    [EmailToCandidateBounceFlagID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToCandidateTxnID]        INT              NOT NULL,
    [BounceFlag]                   BIT              NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_EmailToCandidateBounceFlag_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToCandidateBounceFlagID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    FOREIGN KEY ([EmailToCandidateTxnID]) REFERENCES [dbo].[EmailToCandidateTxn] ([EmailToCandidateTxnID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

