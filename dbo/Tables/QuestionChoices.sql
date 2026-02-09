CREATE TABLE [dbo].[QuestionChoices] (
    [QuestionChoicesID] INT              IDENTITY (1, 1) NOT NULL,
    [QuestionID]        INT              NOT NULL,
    [IsRightChoice]     BIT              NOT NULL,
    [Choice]            VARCHAR (500)    NOT NULL,
    [CompanyID]         TINYINT          NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_QuestionChoices] PRIMARY KEY CLUSTERED ([QuestionChoicesID] ASC) WITH (FILLFACTOR = 90)
);


GO

