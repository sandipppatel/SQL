CREATE TABLE [dbo].[ImportedRequirementMatchedCandidate] (
    [ImportedRequirementMatchedCandidateID] INT              IDENTITY (1, 1) NOT NULL,
    [ImportedRequirementID]                 INT              NOT NULL,
    [CandidateID]                           INT              NOT NULL,
    [Score]                                 DECIMAL (5, 2)   NULL,
    [CreatedDate]                           DATETIME         NOT NULL,
    [CreatedBy]                             INT              NOT NULL,
    [ModifiedDate]                          DATETIME         NULL,
    [ModifiedBy]                            DATETIME         NULL,
    [LinkID]                                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PKImportedRequirementMatchedCandidate] PRIMARY KEY CLUSTERED ([ImportedRequirementMatchedCandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ImportedRequirementMatchedCandidate_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_ImportedRequirementMatchedCandidate_ImportedRequirement] FOREIGN KEY ([ImportedRequirementID]) REFERENCES [dbo].[ImportedRequirement] ([ImportedRequirementID])
);


GO

