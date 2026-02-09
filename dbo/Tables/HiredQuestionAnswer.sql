CREATE TABLE [dbo].[HiredQuestionAnswer] (
    [AnswerID]     INT           IDENTITY (1, 1) NOT NULL,
    [SelectionID]  INT           NOT NULL,
    [QuestionID]   INT           NOT NULL,
    [AnswerText]   VARCHAR (MAX) NULL,
    [CreatedBy]    INT           NOT NULL,
    [CreatedDate]  DATETIME      DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]   INT           NULL,
    [ModifiedDate] DATETIME      NULL,
    [CompanyID]    TINYINT       NOT NULL,
    PRIMARY KEY CLUSTERED ([AnswerID] ASC),
    CONSTRAINT [FK_HiredAnswer_Question] FOREIGN KEY ([QuestionID]) REFERENCES [dbo].[HiredQuestionMaster] ([QuestionID])
);


GO

