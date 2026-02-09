CREATE TABLE [dbo].[AIExceptionLog] (
    [ExceptionID]       INT              IDENTITY (1, 1) NOT NULL,
    [ExceptionModule]   VARCHAR (500)    NULL,
    [ExceptionMessage]  VARCHAR (1500)   NULL,
    [ExceptionDate]     DATETIME         NULL,
    [ReferenceTable]    VARCHAR (255)    NULL,
    [ReferenceID]       INT              NULL,
    [ExceptionSeverity] VARCHAR (10)     NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ExceptionID] ASC) WITH (FILLFACTOR = 90)
);


GO

