CREATE TABLE [dbo].[ErrorService] (
    [ErrorID]     BIGINT           IDENTITY (1, 1) NOT NULL,
    [CreateDate]  DATETIME         NULL,
    [Origin]      VARCHAR (250)    NULL,
    [LogLevel]    VARCHAR (250)    NULL,
    [Message]     VARCHAR (1000)   NULL,
    [Exception]   VARCHAR (MAX)    NULL,
    [StackTrace]  VARCHAR (MAX)    NULL,
    [ServiceType] VARCHAR (100)    NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_NLog] PRIMARY KEY CLUSTERED ([ErrorID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

