CREATE TABLE [dbo].[SupportProviderCandidate] (
    [SupportProviderCandidateID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                INT              NOT NULL,
    [SupportProviderID]          INT              NOT NULL,
    [IsActive]                   BIT              DEFAULT ((1)) NOT NULL,
    [StatusID]                   INT              NOT NULL,
    [IsProviderEditMyProfile]    BIT              DEFAULT ((0)) NOT NULL,
    [CreatedDate]                DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]               DATETIME         NULL,
    [IsRestrictedToOrganization] BIT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SupportProviderCandidateID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

