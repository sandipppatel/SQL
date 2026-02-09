CREATE TABLE [dbo].[COVID19CategoryMaster] (
    [CategoryID]   INT              IDENTITY (1, 1) NOT NULL,
    [CategoryName] VARCHAR (100)    NULL,
    [IsActive]     BIT              NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_COVID19CategoryMaster] PRIMARY KEY CLUSTERED ([CategoryID] ASC) WITH (FILLFACTOR = 90)
);


GO

