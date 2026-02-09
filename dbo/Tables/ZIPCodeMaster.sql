CREATE TABLE [dbo].[ZIPCodeMaster] (
    [ZIPCodeID]            INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ZIPCode]              NVARCHAR (15)    NULL,
    [CityID]               INT              NOT NULL,
    [Latitude]             DECIMAL (9, 6)   NULL,
    [Longitude]            DECIMAL (9, 6)   NULL,
    [Timezone]             INT              NULL,
    [DaylightSaving]       INT              NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_ZIPCodeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    [Ward]                 VARCHAR (150)    NULL,
    [CreatedDate]          DATETIME         NULL,
    [IsApproved]           BIT              CONSTRAINT [DF__ZIPCodeMa__IsApp__516D3BAF] DEFAULT ((0)) NULL,
    [IsEnteredByCandidate] BIT              CONSTRAINT [DF__ZIPCodeMa__IsEnt__52615FE8] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_ZIPCodeMaster] PRIMARY KEY CLUSTERED ([ZIPCodeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ZIPCodeMaster_CityMaster1] FOREIGN KEY ([CityID]) REFERENCES [dbo].[CityMaster] ([CityID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_Zipcodemaster_latitude_longitude]
    ON [dbo].[ZIPCodeMaster]([Latitude] ASC, [Longitude] ASC)
    INCLUDE([CityID], [ZIPCode]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_ZIPCodeMaster_ZIPCode]
    ON [dbo].[ZIPCodeMaster]([ZIPCode] ASC)
    INCLUDE([Latitude], [Longitude], [CityID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_ZIPCodeMaster_CityID]
    ON [dbo].[ZIPCodeMaster]([CityID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_ZIPCodeMaster_CompanyID]
    ON [dbo].[ZIPCodeMaster]([CompanyID] ASC)
    INCLUDE([ZIPCodeID], [CityID], [Latitude], [Longitude]) WITH (FILLFACTOR = 85)
    ON [Index];


GO

CREATE FULLTEXT INDEX ON [dbo].[ZIPCodeMaster]
    ([ZIPCode] LANGUAGE 1033)
    KEY INDEX [PK_ZIPCodeMaster]
    ON [ZipCodeMasterCatalog];


GO

