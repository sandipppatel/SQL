CREATE TABLE [dbo].[RequirementQuestionMaster] (
    [RequirementQuestionID]         INT              IDENTITY (1, 1) NOT NULL,
    [RequirementQuestionCategoryID] INT              NULL,
    [QuestionName]                  VARCHAR (500)    NOT NULL,
    [IsActive]                      BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]                   DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]                  DATETIME         NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([RequirementQuestionID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([RequirementQuestionCategoryID]) REFERENCES [dbo].[RequirementQuestionCategoryMaster] ([RequirementQuestionCategoryID]),
    FOREIGN KEY ([RequirementQuestionCategoryID]) REFERENCES [dbo].[RequirementQuestionCategoryMaster] ([RequirementQuestionCategoryID])
);


GO

