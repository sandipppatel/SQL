CREATE TABLE [dbo].[QuestionBank] (
    [QuestionID]     INT              IDENTITY (1, 1) NOT NULL,
    [QuestionText]   VARCHAR (500)    NOT NULL,
    [QuestionTypeID] INT              NOT NULL,
    [CategoryID]     INT              NOT NULL,
    [CompanyID]      TINYINT          NOT NULL,
    [IsActive]       BIT              NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_QuestionBank] PRIMARY KEY CLUSTERED ([QuestionID] ASC) WITH (FILLFACTOR = 90)
);


GO

