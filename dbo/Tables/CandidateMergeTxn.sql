CREATE TABLE [dbo].[CandidateMergeTxn] (
    [CandidateMergeTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateID]         INT              NULL,
    [MergedCandidateID]   INT              NULL,
    [IsActive]            BIT              NULL,
    [CreatedBy]           INT              NULL,
    [CreatedDate]         DATETIME         NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateMergeTxn] PRIMARY KEY CLUSTERED ([CandidateMergeTxnID] ASC) WITH (FILLFACTOR = 85)
);


GO

