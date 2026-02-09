CREATE TABLE [dbo].[JobCollection] (
    [JobCollectionID]       INT              IDENTITY (1, 1) NOT NULL,
    [Client]                VARCHAR (250)    NULL,
    [JobTitle]              VARCHAR (250)    NULL,
    [Source]                VARCHAR (100)    NULL,
    [Location]              VARCHAR (200)    NULL,
    [ZipCode]               VARCHAR (200)    NULL,
    [JobDescription]        VARCHAR (MAX)    NULL,
    [IsActive]              BIT              NOT NULL,
    [PAI]                   DECIMAL (5, 2)   NULL,
    [EAI]                   DECIMAL (5, 2)   NULL,
    [DAI]                   DECIMAL (5, 2)   NULL,
    [LAI]                   DECIMAL (5, 2)   NULL,
    [CreatedDate]           DATETIME         NULL,
    [IsExpired]             BIT              NULL,
    [JVID]                  VARCHAR (500)    NULL,
    [ExpirationDate]        DATETIME         NULL,
    [JobScrapingCompanyID]  INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [DEUniqueID]            INT              NULL,
    [JobScrapedDate]        DATETIME         NULL,
    [UpdatedDate]           DATETIME         NULL,
    [JobStatus]             INT              NULL,
    [JobCloseDate]          DATETIME         NULL,
    [JobCollectionSourceID] INT              NULL,
    [OtherJobsUniqueID]     VARCHAR (100)    NULL,
    [CityID]                INT              NULL,
    [StateID]               INT              NULL,
    [CountryID]             INT              NULL,
    [CityName]              NVARCHAR (500)   NULL,
    [StateName]             NVARCHAR (500)   NULL,
    [StateShortName]        VARCHAR (3)      NULL,
    CONSTRAINT [PK_JobCollection_new] PRIMARY KEY CLUSTERED ([JobCollectionID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    FOREIGN KEY ([CityID]) REFERENCES [dbo].[CityMaster] ([CityID]),
    FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID]),
    FOREIGN KEY ([JobCollectionSourceID]) REFERENCES [dbo].[JobCollectionSourceMaster] ([JobCollectionSourceID]),
    FOREIGN KEY ([StateID]) REFERENCES [dbo].[StateMaster] ([StateID]),
    CONSTRAINT [FK_JobCollection_JobScrapingCompany] FOREIGN KEY ([JobScrapingCompanyID]) REFERENCES [dbo].[JobScrapingCompany] ([JobScrapingCompanyID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_ZipCode]
    ON [dbo].[JobCollection]([ZipCode] ASC) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [IX_JobCollection_Searchs]
    ON [dbo].[JobCollection]([JobStatus] ASC, [JobTitle] ASC, [Source] ASC, [Location] ASC, [ZipCode] ASC)
    INCLUDE([JobCollectionID], [CreatedDate], [ExpirationDate], [JVID], [IsActive], [JobCollectionSourceID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [IX_JobCollection_IsActive_JobStatus]
    ON [dbo].[JobCollection]([IsActive] ASC, [JobStatus] ASC, [JobCollectionSourceID] ASC, [Location] ASC, [JVID] ASC)
    INCLUDE([CreatedDate], [CityName], [StateName]);


GO

CREATE NONCLUSTERED INDEX [IX_JobCollection_CountryID]
    ON [dbo].[JobCollection]([CountryID] ASC);


GO

CREATE FULLTEXT INDEX ON [dbo].[JobCollection]
    ([Client] LANGUAGE 1033, [JobTitle] LANGUAGE 1033, [Source] LANGUAGE 1033, [Location] LANGUAGE 1033, [ZipCode] LANGUAGE 1033, [JobDescription] LANGUAGE 1033, [JVID] LANGUAGE 1033, [CityName] LANGUAGE 1033, [StateName] LANGUAGE 1033, [StateShortName] LANGUAGE 1033)
    KEY INDEX [PK_JobCollection_new]
    ON [FT_Catalog_JobCollection];


GO

