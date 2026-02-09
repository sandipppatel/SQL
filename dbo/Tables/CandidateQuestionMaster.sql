CREATE TABLE [dbo].[CandidateQuestionMaster] (
    [CandidateQuestionID]         INT              IDENTITY (1, 1) NOT NULL,
    [CandidateQuestionCategoryID] INT              NULL,
    [QuestionName]                VARCHAR (500)    NOT NULL,
    [Options]                     VARCHAR (255)    NOT NULL,
    [IsActive]                    BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]                 DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]                DATETIME         NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateQuestionID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateQuestionCategoryID]) REFERENCES [dbo].[CandidateQuestionCategoryMaster] ([CandidateQuestionCategoryID])
);


GO

