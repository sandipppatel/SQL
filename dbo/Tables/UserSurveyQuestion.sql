CREATE TABLE [dbo].[UserSurveyQuestion] (
    [UserSurveyQuestionID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SurveyInputTypeID]    INT              NOT NULL,
    [UserQuestionText]     VARCHAR (1000)   NULL,
    [CreatedBy]            INT              NOT NULL,
    [CreatedDate]          DATETIME         CONSTRAINT [DF_SourceProsSurveyQuestion_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]           INT              NULL,
    [ModifiedDate]         DATETIME         NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_UserSurveyQuestion_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SourceProsSurveyQuestion] PRIMARY KEY CLUSTERED ([UserSurveyQuestionID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_UserSurveyQuestion_SurveyInputTypes] FOREIGN KEY ([SurveyInputTypeID]) REFERENCES [dbo].[SurveyInputTypes] ([SurveyInputTypeID])
);


GO

