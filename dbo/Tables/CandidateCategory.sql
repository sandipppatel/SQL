CREATE TABLE [dbo].[CandidateCategory] (
    [CandidateCategoryID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]         INT              NULL,
    [PrimaryCategoryID]   INT              NULL,
    [SecondaryCategoryID] INT              NULL,
    [TertiaryCategoryID]  INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateCategoryID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateID]
    ON [dbo].[CandidateCategory]([CandidateID] ASC) WITH (FILLFACTOR = 85);


GO

