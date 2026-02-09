CREATE TABLE [dbo].[CandidateSkillsMaster] (
    [CandidateSkillsMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]             INT              NOT NULL,
    [Skills]                  VARCHAR (MAX)    NULL,
    [SkillsID]                VARCHAR (MAX)    NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateSkillsMasterID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

