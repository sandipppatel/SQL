CREATE TABLE [dbo].[CountryTimeZone] (
    [CountryTimeZoneID] INT              IDENTITY (1, 1) NOT NULL,
    [CountryID]         INT              NULL,
    [TimeFormat]        VARCHAR (50)     NULL,
    [TimeOffset]        VARCHAR (10)     NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CountryTimeZone] PRIMARY KEY CLUSTERED ([CountryTimeZoneID] ASC) WITH (FILLFACTOR = 90)
);


GO

