CREATE TABLE [dbo].[SurveyResponse] (
    [SurveyResponseId]   INT              IDENTITY (1, 1) NOT NULL,
    [MemberId]           INT              NOT NULL,
    [SurveyMemberTypeID] INT              NOT NULL,
    [SurveyMasterID]     INT              NOT NULL,
    [StartDateUtc]       DATETIME         NOT NULL,
    [EndDateUtc]         DATETIME         NOT NULL,
    [EventMasterId]      INT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SurveyResponse] PRIMARY KEY CLUSTERED ([SurveyResponseId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SurveyResponse_CommunityEventMaster] FOREIGN KEY ([EventMasterId]) REFERENCES [dbo].[CommunityEventMaster] ([CommunityEventID]),
    CONSTRAINT [FK_SurveyResponse_SurveyMaster] FOREIGN KEY ([SurveyMasterID]) REFERENCES [dbo].[SurveyMaster] ([SurveyMasterId]),
    CONSTRAINT [FK_SurveyResponse_SurveyMemberType] FOREIGN KEY ([SurveyMemberTypeID]) REFERENCES [dbo].[SurveyMemberType] ([SurveyMemberTypeID])
);


GO

CREATE NONCLUSTERED INDEX [IX_SurveyResponse_SurveyMasterID]
    ON [dbo].[SurveyResponse]([SurveyMasterID] ASC, [StartDateUtc] ASC) WITH (FILLFACTOR = 85);


GO

