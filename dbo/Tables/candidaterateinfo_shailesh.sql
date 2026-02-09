CREATE TABLE [dbo].[candidaterateinfo_shailesh] (
    [EMPLOYEE NAME] VARCHAR (8000)   NULL,
    [CLIENT NAME]   VARCHAR (100)    NOT NULL,
    [PAYROLL ITEM]  VARCHAR (150)    NOT NULL,
    [BILL RATE]     NUMERIC (9, 2)   NOT NULL,
    [Start Date]    DATETIME         NOT NULL,
    [End Date]      DATETIME         NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL
);


GO

