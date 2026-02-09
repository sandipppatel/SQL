CREATE TABLE [dbo].[CandidatePastEmployment] (
    [CandidatePastEmploymentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmployerName]              VARCHAR (500)    NOT NULL,
    [StartDate]                 DATETIME         NULL,
    [EndDate]                   DATETIME         NULL,
    [Comments]                  VARCHAR (1000)   NULL,
    [Location]                  VARCHAR (500)    NULL,
    [CandidateID]               INT              NOT NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_CandidatePastEmployment_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [JobTitle]                  VARCHAR (500)    NULL,
    [IsActive]                  BIT              DEFAULT ((0)) NOT NULL,
    [PastEmploymentDescription] VARCHAR (MAX)    NULL,
    [JobSatisfactionRating]     TINYINT          NULL,
    [ChallengesInJob]           VARCHAR (100)    NULL,
    [CandidateDescription]      VARCHAR (MAX)    NULL,
    [AdditionalJobComment]      VARCHAR (100)    NULL,
    [IsCurrentlyWorkingHere]    BIT              DEFAULT ((1)) NULL,
    [AchievementInJob]          VARCHAR (100)    NULL,
    [CareerBreakTypeID]         INT              NULL,
    [IsWorkRemotely]            BIT              NULL,
    [YearsOfExperience]         DECIMAL (5, 2)   NULL,
    [SkillsID]                  VARCHAR (MAX)    NULL,
    [ExperienceType]            VARCHAR (50)     NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    [SourceHiringID]            INT              NULL,
    CONSTRAINT [PK_CandidatePastEmployment] PRIMARY KEY CLUSTERED ([CandidatePastEmploymentID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidatePastEmployment_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidatePastEmployment_CareerBreakTypeMaster] FOREIGN KEY ([CareerBreakTypeID]) REFERENCES [dbo].[CareerBreakTypeMaster] ([CareerBreakTypeID]),
    CONSTRAINT [FK_CandidatePastEmployment_SourceHiring] FOREIGN KEY ([SourceHiringID]) REFERENCES [dbo].[SourceHiringMaster] ([SourceHiringID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateID_IsActive]
    ON [dbo].[CandidatePastEmployment]([CandidateID] ASC, [CompanyID] ASC, [IsActive] ASC)
    INCLUDE([CandidatePastEmploymentID], [EmployerName], [StartDate], [EndDate], [Comments], [Location], [JobTitle], [PastEmploymentDescription]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [IX_CandidatePastEmployment_CandidateID]
    ON [dbo].[CandidatePastEmployment]([CandidateID] DESC, [EmployerName] ASC) WHERE ([JobTitle] IS NOT NULL) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_StartDate_CandidateID]
    ON [dbo].[CandidatePastEmployment]([StartDate] ASC, [CandidateID] ASC)
    INCLUDE([EmployerName], [JobTitle]) WITH (FILLFACTOR = 85);


GO

