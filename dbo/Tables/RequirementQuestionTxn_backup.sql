CREATE TABLE [dbo].[RequirementQuestionTxn_backup] (
    [QuestionID]            INT              IDENTITY (1, 1) NOT NULL,
    [QuestionText]          VARCHAR (500)    NOT NULL,
    [QuestionTypeID]        INT              NOT NULL,
    [RequirementQuestionID] INT              NOT NULL,
    [CompanyID]             TINYINT          NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL
);


GO

