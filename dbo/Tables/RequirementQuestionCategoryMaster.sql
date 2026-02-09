CREATE TABLE [dbo].[RequirementQuestionCategoryMaster] (
    [RequirementQuestionCategoryID] INT              IDENTITY (1, 1) NOT NULL,
    [CategoryName]                  VARCHAR (255)    NOT NULL,
    [Options]                       VARCHAR (255)    NOT NULL,
    [IsActive]                      BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]                   DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]                  DATETIME         NULL,
    [ActionName]                    VARCHAR (50)     NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([RequirementQuestionCategoryID] ASC) WITH (FILLFACTOR = 90)
);


GO

