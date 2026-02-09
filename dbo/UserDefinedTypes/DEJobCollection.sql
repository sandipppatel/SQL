CREATE TYPE [dbo].[DEJobCollection] AS TABLE (
    [Client]              VARCHAR (250) NULL,
    [JobTitle]            VARCHAR (250) NULL,
    [Location]            VARCHAR (200) NULL,
    [ZipCode]             VARCHAR (250) NULL,
    [JobDescription]      VARCHAR (MAX) NULL,
    [JVID]                VARCHAR (250) NULL,
    [DEUniqueID]          INT           NULL,
    [JobScrapedDate]      DATETIME      NULL,
    [OnetSOCCodeMasterId] VARCHAR (250) NULL,
    [City]                VARCHAR (250) NULL,
    [State]               VARCHAR (250) NULL,
    [Country]             VARCHAR (250) NULL,
    [StateShortName]      VARCHAR (4)   NULL);


GO

