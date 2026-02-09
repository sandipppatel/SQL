CREATE TABLE [dbo].[CandidateJobRecommendation] (
    [RecommendationID]         INT           IDENTITY (1, 1) NOT NULL,
    [CandidateID]              INT           NOT NULL,
    [RequirementID]            INT           NOT NULL,
    [RecommendationScore]      FLOAT (53)    NULL,
    [RecommendationSource]     VARCHAR (250) NULL,
    [RecommendationTimeStamp]  NCHAR (10)    NULL,
    [AuditLogID]               INT           NULL,
    [CandidateSearchHistoryId] INT           NULL,
    CONSTRAINT [PK_CandidateJobRecommendation] PRIMARY KEY CLUSTERED ([RecommendationID] ASC)
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'''EMAIL_ALERT'', ''TEXT_SEARCH'', ''RESUME_MATCH'', ''BEHAVIOR_BASED'', ''COMBINED_SEARCH''', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'CandidateJobRecommendation', @level2type = N'COLUMN', @level2name = N'RecommendationSource';


GO

