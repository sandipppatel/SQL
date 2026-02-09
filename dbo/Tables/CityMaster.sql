CREATE TABLE [dbo].[CityMaster] (
    [CityID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CityName]  NVARCHAR (250)   NOT NULL,
    [StateID]   INT              NOT NULL,
    [CompanyID] TINYINT          CONSTRAINT [DF_CityMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CityMaster] PRIMARY KEY CLUSTERED ([CityID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CityMaster_StateMaster] FOREIGN KEY ([StateID]) REFERENCES [dbo].[StateMaster] ([StateID]),
    CONSTRAINT [Uq_CityName] UNIQUE NONCLUSTERED ([CityName] ASC, [CityID] ASC) WITH (FILLFACTOR = 85)
);


GO

CREATE NONCLUSTERED INDEX [IX_CityMaster_CityName]
    ON [dbo].[CityMaster]([CityName] ASC) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [IX_CityMaster_CompanyID]
    ON [dbo].[CityMaster]([CompanyID] ASC) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [IX_CityMaster_StateID]
    ON [dbo].[CityMaster]([StateID] ASC) WITH (FILLFACTOR = 85);


GO

CREATE FULLTEXT INDEX ON [dbo].[CityMaster]
    ([CityName] LANGUAGE 1033)
    KEY INDEX [PK_CityMaster]
    ON [CItyMaster];


GO

