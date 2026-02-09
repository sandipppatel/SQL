CREATE TABLE [dbo].[SaveLog] (
    [ID]        INT              IDENTITY (1, 1) NOT NULL,
    [SaveLogID] INT              NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SaveLog] PRIMARY KEY CLUSTERED ([ID] ASC) WITH (FILLFACTOR = 90)
);


GO

