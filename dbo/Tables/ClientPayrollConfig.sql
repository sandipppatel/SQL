CREATE TABLE [dbo].[ClientPayrollConfig] (
    [ClientPayrollConfigID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]              INT              NOT NULL,
    [QBTPayrollTypeID]      INT              NOT NULL,
    [CompanyID]             INT              NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientPayrollConfig] PRIMARY KEY CLUSTERED ([ClientPayrollConfigID] ASC) WITH (FILLFACTOR = 90)
);


GO

