CREATE TABLE [dbo].[JobCollectionLog] (
    [JobCollectionLogID]   INT              IDENTITY (1, 1) NOT NULL,
    [Client]               VARCHAR (250)    NULL,
    [JobTitle]             VARCHAR (250)    NULL,
    [Source]               VARCHAR (100)    NULL,
    [Location]             VARCHAR (200)    NULL,
    [ZipCode]              VARCHAR (200)    NULL,
    [JobDescription]       VARCHAR (MAX)    NULL,
    [IsActive]             BIT              NOT NULL,
    [PAI]                  DECIMAL (5, 2)   NULL,
    [EAI]                  DECIMAL (5, 2)   NULL,
    [DAI]                  DECIMAL (5, 2)   NULL,
    [LAI]                  DECIMAL (5, 2)   NULL,
    [CreatedDate]          DATETIME         NULL,
    [IsExpired]            BIT              NULL,
    [JVID]                 VARCHAR (200)    NULL,
    [ExpirationDate]       DATETIME         NULL,
    [ScoreDate]            DATETIME         NULL,
    [JobCollectionID]      INT              NOT NULL,
    [JobScrapingCompanyID] INT              NULL,
    [CreatedBy]            INT              NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobCollectionLog_new] PRIMARY KEY CLUSTERED ([JobCollectionLogID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_JobCollectionLog_JobCollection] FOREIGN KEY ([JobCollectionID]) REFERENCES [dbo].[JobCollection] ([JobCollectionID]),
    CONSTRAINT [FK_JobCollectionLog_JobScrapingCompany] FOREIGN KEY ([JobScrapingCompanyID]) REFERENCES [dbo].[JobScrapingCompany] ([JobScrapingCompanyID])
);


GO

