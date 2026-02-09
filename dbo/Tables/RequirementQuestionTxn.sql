CREATE TABLE [dbo].[RequirementQuestionTxn] (
    [RequirementQuestionTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [QuestionID]               INT              NOT NULL,
    [RequirementQuestionID]    INT              NOT NULL,
    [CompanyID]                TINYINT          NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementQuestionTxn] PRIMARY KEY CLUSTERED ([RequirementQuestionTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementQuestionTxn_QuestionBank] FOREIGN KEY ([QuestionID]) REFERENCES [dbo].[QuestionBank] ([QuestionID]),
    CONSTRAINT [FK_RequirementQuestionTxn_RequirementQuestion] FOREIGN KEY ([RequirementQuestionID]) REFERENCES [dbo].[RequirementQuestion] ([RequirementQuestionID])
);


GO

