CREATE TABLE [dbo].[SurveyOfferedAnswer] (
    [SurveyOfferedAnswerID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SurveyQuestionID]      INT              NOT NULL,
    [OfferedAnswerText]     VARCHAR (1000)   NULL,
    [CreatedBy]             INT              NOT NULL,
    [CreatedDate]           DATETIME         CONSTRAINT [DF_SurveyOfferedAnswer_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]            INT              NULL,
    [ModifiedDate]          DATETIME         NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_SurveyOfferedAnswer_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SurveyOfferedAnswer] PRIMARY KEY CLUSTERED ([SurveyOfferedAnswerID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SurveyOfferedAnswer_SurveyQuestion] FOREIGN KEY ([SurveyQuestionID]) REFERENCES [dbo].[SurveyQuestion] ([SurveyQuestionID])
);


GO

