CREATE TABLE [dbo].[CandidateSelfApplied] (
    [CandidateSelfAppliedID] INT              IDENTITY (1, 1) NOT NULL,
    [MultipleSelectionID]    INT              NOT NULL,
    [AppliedByCandidate]     BIT              NOT NULL,
    [CreatedDate]            DATETIME         DEFAULT (getdate()) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateSelfAppliedID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID]),
    FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID]),
    FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID]),
    FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID])
);


GO

