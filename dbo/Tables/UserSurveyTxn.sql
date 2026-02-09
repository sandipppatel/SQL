CREATE TABLE [dbo].[UserSurveyTxn] (
    [UserSurveyTxnID]  INT              IDENTITY (1, 1) NOT NULL,
    [SurveyResponseID] INT              NOT NULL,
    [ReviewPeriodID]   INT              NOT NULL,
    [CompanyID]        INT              NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserSurveyTxn] PRIMARY KEY CLUSTERED ([UserSurveyTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserSurveyTxn_SurveyResponse] FOREIGN KEY ([SurveyResponseID]) REFERENCES [dbo].[SurveyResponse] ([SurveyResponseId]),
    CONSTRAINT [FK_UserSurveyTxn_SurveyReviewPeriod] FOREIGN KEY ([ReviewPeriodID]) REFERENCES [dbo].[SurveyReviewPeriod] ([ReviewPeriodID])
);


GO

