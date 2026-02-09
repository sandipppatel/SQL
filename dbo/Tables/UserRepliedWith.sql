CREATE TABLE [dbo].[UserRepliedWith] (
    [UserRepliedWithID]         INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]                    INT              NOT NULL,
    [UserSurveyQuestionID]      INT              NOT NULL,
    [UserSurveyOfferedAnswerID] INT              NULL,
    [RepliedDate]               DATETIME         CONSTRAINT [DF_UserRepliedWith_RepliedDate] DEFAULT (getdate()) NOT NULL,
    [ReviewPeriodID]            INT              NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_UserRepliedWith_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserRepliedWith] PRIMARY KEY CLUSTERED ([UserRepliedWithID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserRepliedWith_SurveyReviewPeriod] FOREIGN KEY ([ReviewPeriodID]) REFERENCES [dbo].[SurveyReviewPeriod] ([ReviewPeriodID]),
    CONSTRAINT [FK_UserRepliedWith_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_UserRepliedWith_UserSurveyOfferedAnswer] FOREIGN KEY ([UserSurveyOfferedAnswerID]) REFERENCES [dbo].[UserSurveyOfferedAnswer] ([UserSurveyOfferedAnswerID]),
    CONSTRAINT [FK_UserRepliedWith_UserSurveyQuestion] FOREIGN KEY ([UserSurveyQuestionID]) REFERENCES [dbo].[UserSurveyQuestion] ([UserSurveyQuestionID])
);


GO

