CREATE TABLE [dbo].[CandidateEngagementEntityValueTxn] (
    [CandidateEngagementEntityValueTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateEngagementEntityValueID]    INT              NOT NULL,
    [CandidateEngagementTxnID]            INT              NOT NULL,
    [EntityValue]                         VARCHAR (2000)   NULL,
    [CreatedBy]                           INT              NOT NULL,
    [CreatedDate]                         DATETIME         NOT NULL,
    [LinkID]                              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateEngagementEntityValueTxn] PRIMARY KEY CLUSTERED ([CandidateEngagementEntityValueTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateEngagementEntityValueTxn_CandidateEngagementEntityValue] FOREIGN KEY ([CandidateEngagementEntityValueID]) REFERENCES [dbo].[CandidateEngagementEntityValue] ([CandidateEngagementEntityValueID]),
    CONSTRAINT [FK_CandidateEngagementEntityValueTxn_CandidateEngagementTxn] FOREIGN KEY ([CandidateEngagementTxnID]) REFERENCES [dbo].[CandidateEngagementTxn] ([CandidateEngagementTxnID])
);


GO

