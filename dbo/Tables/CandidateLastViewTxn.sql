CREATE TABLE [dbo].[CandidateLastViewTxn] (
    [CandidateLastViewTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]            INT              NOT NULL,
    [RequirementID]          INT              NOT NULL,
    [CreatedDate]            DATETIME         NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateLastViewTxn] PRIMARY KEY CLUSTERED ([CandidateLastViewTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateLastViewTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateLastViewTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

