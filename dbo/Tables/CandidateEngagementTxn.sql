CREATE TABLE [dbo].[CandidateEngagementTxn] (
    [CandidateEngagementTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateEngagementID]    INT              NOT NULL,
    [EngagementStatusID]       INT              NOT NULL,
    [CreatedBy]                INT              NOT NULL,
    [CreatedDate]              DATETIME         NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateEngagementTxn] PRIMARY KEY CLUSTERED ([CandidateEngagementTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateEngagementTxn_EngagementStatusMaster] FOREIGN KEY ([EngagementStatusID]) REFERENCES [dbo].[EngagementStatusMaster] ([EngagementStatusID])
);


GO

