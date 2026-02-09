CREATE TYPE [dbo].[ContactColumnValueTxnIUType] AS TABLE (
    [ID]                   INT           NOT NULL,
    [ContactColumnValueID] INT           NULL,
    [ContactColumnID]      INT           NOT NULL,
    [ColumnValue]          VARCHAR (500) NOT NULL);


GO

