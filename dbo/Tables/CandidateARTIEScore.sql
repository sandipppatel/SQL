CREATE TABLE [dbo].[CandidateARTIEScore] (
    [ArtiScoreID]              INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]              INT              NOT NULL,
    [RequirementID]            INT              NOT NULL,
    [CandidateScore]           INT              NULL,
    [CandidateRangamScore]     INT              NULL,
    [CandidateEducationScore]  INT              NULL,
    [CandidateExperienceScore] INT              NULL,
    [CandidateSematicScore]    INT              NULL,
    [CandidateSkillScore]      INT              NULL,
    [ResumeCreatedDate]        DATETIME         NULL,
    [Distance]                 NUMERIC (5, 2)   NULL,
    [Label]                    VARCHAR (250)    NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ArtiScoreID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

