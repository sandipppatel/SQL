CREATE TABLE [dbo].[SenseToVecRecommendation] (
    [SenseToVecRecommendationID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]              INT              NOT NULL,
    [SkillSearched]              VARCHAR (MAX)    NULL,
    [SearchResultID]             VARCHAR (MAX)    NULL,
    [SkillChosedID]              VARCHAR (MAX)    NULL,
    [UserID]                     INT              NOT NULL,
    [FlagID]                     BIT              NULL,
    [CreatedDate]                DATETIME         NULL,
    [ModifiedBy]                 INT              NULL,
    [ModifiedDate]               DATETIME         NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SenseToVecRecommendationID] ASC) WITH (FILLFACTOR = 90)
);


GO

