CREATE TABLE [dbo].[UserSurveyOfferedAnswer] (
    [UserSurveyOfferedAnswerID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserSurveyQuestionID]      INT              NOT NULL,
    [UserOfferedAnswerText]     INT              NOT NULL,
    [CreatedBy]                 INT              NOT NULL,
    [CreatedDate]               DATETIME         CONSTRAINT [DF_SourceProsSurveyOfferedAnswer_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                INT              NULL,
    [ModifiedDate]              DATETIME         NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_UserSurveyOfferedAnswer_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SourceProsSurveyOfferedAnswer] PRIMARY KEY CLUSTERED ([UserSurveyOfferedAnswerID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SourceProsSurveyOfferedAnswer_SourceProsSurveyQuestion] FOREIGN KEY ([UserSurveyQuestionID]) REFERENCES [dbo].[UserSurveyQuestion] ([UserSurveyQuestionID])
);


GO

