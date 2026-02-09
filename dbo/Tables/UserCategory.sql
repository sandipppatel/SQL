CREATE TABLE [dbo].[UserCategory] (
    [UserCategoryId]   INT              IDENTITY (1, 1) NOT NULL,
    [UserCategoryName] VARCHAR (50)     NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserCategory] PRIMARY KEY CLUSTERED ([UserCategoryId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

