CREATE TABLE [dbo].[CandidateExperience] (
    [ExperienceID]      INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]       INT              NULL,
    [TimePeriod]        VARCHAR (250)    NULL,
    [YearsOfExperience] DECIMAL (5, 2)   NULL,
    [JobTitle]          VARCHAR (2000)   NULL,
    [Organization]      VARCHAR (500)    NULL,
    [Location]          VARCHAR (250)    NULL,
    [SkillsID]          VARCHAR (MAX)    NULL,
    [ExperienceType]    VARCHAR (50)     NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ExperienceMaster] PRIMARY KEY CLUSTERED ([ExperienceID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ExperienceMaster_CandidateMaster] FOREIGN KEY ([ExperienceID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

