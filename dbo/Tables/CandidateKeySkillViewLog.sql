CREATE TABLE [dbo].[CandidateKeySkillViewLog] (
    [ViewLogId]        INT              IDENTITY (1, 1) NOT NULL,
    [CandidateId]      INT              NULL,
    [KeySkillDate]     DATETIME         NULL,
    [SubmittedTo]      INT              NULL,
    [KeySkillPushDate] DATETIME         NULL,
    [InternalExternal] NVARCHAR (100)   NULL,
    [ClientId]         INT              NULL,
    [CreatedDate]      DATETIME         DEFAULT (getdate()) NOT NULL,
    [CreatedBy]        INT              NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateKeySkillViewLog] PRIMARY KEY CLUSTERED ([ViewLogId] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_CandidateKeySkillViewLog_CandidateMaster] FOREIGN KEY ([CandidateId]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

