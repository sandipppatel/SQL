CREATE TABLE [dbo].[SurveyQuestion] (
    [SurveyQuestionID]  INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SurveyInputTypeID] INT              NOT NULL,
    [QuestionText]      VARCHAR (1000)   NULL,
    [CreatedBy]         INT              NOT NULL,
    [CreatedDate]       DATETIME         CONSTRAINT [DF_SurveyQuestion_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]        INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_SurveyQuestion_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsAttachment]      BIT              NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SurveyQuestion] PRIMARY KEY CLUSTERED ([SurveyQuestionID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SurveyQuestion_SurveyInputTypes] FOREIGN KEY ([SurveyInputTypeID]) REFERENCES [dbo].[SurveyInputTypes] ([SurveyInputTypeID])
);


GO

