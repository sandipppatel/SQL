CREATE TABLE [dbo].[QuestionJobTitleTxn] (
    [QuestionJobTitleTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [QuestionID]            INT              NOT NULL,
    [JobTitleID]            INT              NOT NULL,
    [CompanyID]             TINYINT          NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_QuestionJobTitleTxn] PRIMARY KEY CLUSTERED ([QuestionJobTitleTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_QuestionJobTitleTxn_JobTitleMaster] FOREIGN KEY ([JobTitleID]) REFERENCES [dbo].[JobTitleMaster] ([JobTitleID]),
    CONSTRAINT [FK_QuestionJobTitleTxn_QuestionBank] FOREIGN KEY ([QuestionID]) REFERENCES [dbo].[QuestionBank] ([QuestionID])
);


GO

