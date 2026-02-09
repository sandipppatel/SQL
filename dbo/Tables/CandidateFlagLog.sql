CREATE TABLE [dbo].[CandidateFlagLog] (
    [CandidateFlagLogID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]        INT              NOT NULL,
    [FlagID]             INT              NOT NULL,
    [CreatedDate]        DATETIME         DEFAULT (getdate()) NOT NULL,
    [IsInterested]       BIT              DEFAULT ((0)) NOT NULL,
    [InterestedDate]     DATETIME         NULL,
    [Note]               VARCHAR (500)    NULL,
    [RequirementID]      INT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateFlagLogID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateFlagLog_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateFlagLog_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

