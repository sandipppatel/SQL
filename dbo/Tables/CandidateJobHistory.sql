CREATE TABLE [dbo].[CandidateJobHistory] (
    [CandidateJobHistoryID] INT              IDENTITY (1, 1) NOT NULL,
    [EmployerName]          VARCHAR (500)    NOT NULL,
    [JobTitle]              VARCHAR (500)    NULL,
    [EmployedStartDate]     DATETIME         NOT NULL,
    [EmployedEndDate]       DATETIME         NULL,
    [JobDuties]             VARCHAR (1000)   NULL,
    [JobSatisfactionRating] TINYINT          NULL,
    [AchievementInJob]      VARCHAR (1000)   NULL,
    [ChallengesInJob]       VARCHAR (1000)   NULL,
    [AdditionalJobComment]  VARCHAR (1000)   NULL,
    [CandidateID]           INT              NOT NULL,
    [IsActive]              BIT              CONSTRAINT [DF__Candidate__IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateJobHistory] PRIMARY KEY CLUSTERED ([CandidateJobHistoryID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateJobHistory_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

