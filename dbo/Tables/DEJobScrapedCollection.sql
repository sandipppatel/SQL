CREATE TABLE [dbo].[DEJobScrapedCollection] (
    [DEJobCollection]     INT           IDENTITY (1, 1) NOT NULL,
    [Client]              VARCHAR (250) NULL,
    [JobTitle]            VARCHAR (250) NULL,
    [Location]            VARCHAR (200) NULL,
    [ZipCode]             VARCHAR (250) NULL,
    [JobDescription]      VARCHAR (MAX) NULL,
    [JVID]                VARCHAR (250) NULL,
    [DEUniqueID]          INT           NULL,
    [JobScrapedDate]      DATETIME      NULL,
    [OnetSOCCodeMasterId] VARCHAR (250) NULL,
    [CreateDate]          DATETIME      NULL,
    [City]                VARCHAR (250) NULL,
    [State]               VARCHAR (250) NULL,
    [Country]             VARCHAR (250) NULL,
    [StateShortName]      VARCHAR (4)   NULL,
    PRIMARY KEY CLUSTERED ([DEJobCollection] ASC)
);


GO

