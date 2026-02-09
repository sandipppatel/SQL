CREATE TABLE [dbo].[SurveyQuestionAction] (
    [SurveyQuestionActionID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ActionID]               INT              NOT NULL,
    [SurveyQuestionID]       INT              NOT NULL,
    [CompanyID]              TINYINT          CONSTRAINT [DF_SurveyQuestionAction_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SurveyQuestionAction] PRIMARY KEY CLUSTERED ([SurveyQuestionActionID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SurveyQuestionAction_SurveyQuestion] FOREIGN KEY ([SurveyQuestionID]) REFERENCES [dbo].[SurveyQuestion] ([SurveyQuestionID])
);


GO

