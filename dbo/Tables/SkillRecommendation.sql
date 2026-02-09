CREATE TABLE [dbo].[SkillRecommendation] (
    [RequirementID]         INT              NOT NULL,
    [SkillSearched]         VARCHAR (MAX)    NULL,
    [SearchResultID]        VARCHAR (MAX)    NULL,
    [SkillChosedID]         VARCHAR (MAX)    NULL,
    [UserID]                INT              NOT NULL,
    [FlagID]                BIT              NULL,
    [SkillRecommendationID] INT              IDENTITY (1, 1) NOT NULL,
    [CreatedDate]           DATETIME         NULL,
    [ModifiedBy]            INT              NULL,
    [ModifiedDate]          DATETIME         NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SkillRecommendationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

