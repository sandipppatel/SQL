CREATE TABLE [dbo].[ExecutiveSummary] (
    [ClientName] VARCHAR (100)    NOT NULL,
    [Status]     VARCHAR (25)     NULL,
    [TotalCount] INT              NULL,
    [StartDate]  DATETIME         NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL
);


GO

