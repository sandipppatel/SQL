CREATE TABLE [dbo].[CandidateQuestionCategoryMaster] (
    [CandidateQuestionCategoryID] INT              IDENTITY (1, 1) NOT NULL,
    [CategoryName]                VARCHAR (255)    NOT NULL,
    [ActionName]                  VARCHAR (50)     NULL,
    [IsActive]                    BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]                 DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]                DATETIME         NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateQuestionCategoryID] ASC) WITH (FILLFACTOR = 90)
);


GO

