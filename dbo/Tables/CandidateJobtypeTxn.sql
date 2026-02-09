CREATE TABLE [dbo].[CandidateJobtypeTxn] (
    [CandidateJobtypeTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateID]           INT              NOT NULL,
    [JobTypeID]             INT              NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_CandidateJobtypeTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateJobtypeTxn] PRIMARY KEY CLUSTERED ([CandidateJobtypeTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateJobtypeTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateJobtypeTxn_JobTypeMaster] FOREIGN KEY ([JobTypeID]) REFERENCES [dbo].[JobTypeMaster] ([JobTypeID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateJobtypeTxn_CandidateID_JobTypeID]
    ON [dbo].[CandidateJobtypeTxn]([CandidateID] DESC, [JobTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

