CREATE TABLE [dbo].[CandidateJobCollectionStatusTxn] (
    [CandidateJobCollectionStatusTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateJobCollectionTxnID]       INT              NOT NULL,
    [DirectJobStatusMasterID]           INT              NOT NULL,
    [StatusDate]                        DATETIME         NOT NULL,
    [IsActive]                          BIT              NOT NULL,
    [CreatedDate]                       DATETIME         NOT NULL,
    [CreatedBy]                         INT              NOT NULL,
    [ModifiedDate]                      DATETIME         NULL,
    [ModifedBy]                         INT              NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateJobCollectionStatusTxn] PRIMARY KEY CLUSTERED ([CandidateJobCollectionStatusTxnID] ASC) WITH (FILLFACTOR = 95),
    CONSTRAINT [FK_CandidateJobCollectionStatusTxn_CandidateJobCollectionTxn] FOREIGN KEY ([CandidateJobCollectionTxnID]) REFERENCES [dbo].[CandidateJobCollectionTxn] ([CandidateJobCollectionTxnID]),
    CONSTRAINT [FK_CandidateJobCollectionStatusTxn_DirectJobStatusMaster] FOREIGN KEY ([DirectJobStatusMasterID]) REFERENCES [dbo].[DirectJobStatusMaster] ([DirectJobStatusMasterID])
);


GO

