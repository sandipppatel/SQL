CREATE TABLE [dbo].[StateMaster] (
    [StateID]        INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [StateName]      NVARCHAR (250)   NOT NULL,
    [StateShortName] VARCHAR (3)      NOT NULL,
    [CountryID]      INT              NOT NULL,
    [RegionID]       INT              NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_StateMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_StateMaster] PRIMARY KEY CLUSTERED ([StateID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_StateMaster_CountryMaster] FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID])
);


GO

CREATE FULLTEXT INDEX ON [dbo].[StateMaster]
    ([StateName] LANGUAGE 1033)
    KEY INDEX [PK_StateMaster]
    ON [StateMaster];


GO

