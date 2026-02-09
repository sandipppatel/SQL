CREATE TABLE [dbo].[PolandZipcode] (
    [ZIPCodeID]        INT              NOT NULL,
    [ZIPCode]          NVARCHAR (15)    NOT NULL,
    [CityID]           INT              NOT NULL,
    [CityName]         VARCHAR (100)    NOT NULL,
    [StateID]          INT              NOT NULL,
    [StateName]        VARCHAR (100)    NOT NULL,
    [StateShortName]   VARCHAR (3)      NOT NULL,
    [CountryName]      VARCHAR (100)    NOT NULL,
    [CountryID]        INT              NOT NULL,
    [CountryShortName] VARCHAR (3)      NOT NULL,
    [Latitude]         DECIMAL (9, 6)   NULL,
    [Longitude]        DECIMAL (9, 6)   NULL,
    [Timezone]         INT              NULL,
    [DaylightSaving]   INT              NULL,
    [CompanyID]        TINYINT          NOT NULL,
    [RegionName]       VARCHAR (50)     NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL
);


GO

