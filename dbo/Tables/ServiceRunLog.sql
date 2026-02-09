CREATE TABLE [dbo].[ServiceRunLog] (
    [RunID]       INT           IDENTITY (1, 1) NOT NULL,
    [ServiceName] VARCHAR (100) NULL,
    [RunDateTime] DATETIME      NULL,
    CONSTRAINT [PK__ServiceR__A259D53D4CE75AB1] PRIMARY KEY CLUSTERED ([RunID] ASC) WITH (FILLFACTOR = 90)
);


GO

