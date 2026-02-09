CREATE TABLE [dbo].[ResumeMatchRAGLog] (
    [ResumeMatchRAGLogID] INT            IDENTITY (1, 1) NOT NULL,
    [RequirementID]       INT            NULL,
    [CandidateID]         INT            NULL,
    [Score]               NUMERIC (5, 2) NULL,
    [RequirementSourceID] INT            NULL,
    [CreatedDate]         DATETIME       NULL,
    [CreatedBy]           INT            NULL,
    PRIMARY KEY CLUSTERED ([ResumeMatchRAGLogID] ASC),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID]),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    FOREIGN KEY ([RequirementSourceID]) REFERENCES [dbo].[RequirementSourceMaster] ([RequirementSourceID])
);


GO

