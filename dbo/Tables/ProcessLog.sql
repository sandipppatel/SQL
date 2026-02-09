CREATE TABLE [dbo].[ProcessLog] (
    [Data]          VARCHAR (MAX)    NULL,
    [ID]            INT              IDENTITY (1, 1) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    [SourceID]      INT              NULL,
    [CreatedDate]   DATETIME         NULL,
    [ServiceName]   NVARCHAR (250)   NULL,
    [Logtime]       DATETIME         NULL,
    [ProcessStatus] VARCHAR (150)    NULL,
    [ReferenceID]   INT              NULL,
    PRIMARY KEY CLUSTERED ([ID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

