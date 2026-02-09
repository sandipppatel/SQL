CREATE TABLE [dbo].[TsInterviewFeedback] (
    [TsInterviewFeedbackID] INT              IDENTITY (1, 1) NOT NULL,
    [InterviewID]           INT              NOT NULL,
    [RelevantExperience]    NVARCHAR (50)    NOT NULL,
    [EducationalBackground] NVARCHAR (100)   NOT NULL,
    [SkillsFeedback]        NVARCHAR (MAX)   NOT NULL,
    [Status]                NVARCHAR (50)    NOT NULL,
    [StatusDescription]     NVARCHAR (MAX)   NOT NULL,
    [Summary]               NVARCHAR (MAX)   NOT NULL,
    [HiringManagerEmail]    NVARCHAR (255)   NOT NULL,
    [CreatedDate]           DATETIME         CONSTRAINT [DF_TsInterviewFeddback_CreatedDatet] DEFAULT (getdate()) NOT NULL,
    [UpdatedDate]           DATETIME         NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TsInterviewFeddback] PRIMARY KEY CLUSTERED ([TsInterviewFeedbackID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TsInterviewFeddback_InterviewMaster] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID])
);


GO

