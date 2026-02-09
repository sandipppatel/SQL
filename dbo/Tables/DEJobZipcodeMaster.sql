CREATE TABLE [dbo].[DEJobZipcodeMaster] (
    [ZIPCodeID]            INT              IDENTITY (1, 1) NOT NULL,
    [ZIPCode]              NVARCHAR (15)    NULL,
    [CityID]               INT              NOT NULL,
    [Latitude]             DECIMAL (9, 6)   NULL,
    [Longitude]            DECIMAL (9, 6)   NULL,
    [Timezone]             INT              NULL,
    [DaylightSaving]       INT              NULL,
    [CompanyID]            INT              NULL,
    [Ward]                 VARCHAR (150)    NULL,
    [CreatedDate]          DATETIME         NULL,
    [IsApproved]           BIT              NULL,
    [IsEnteredByCandidate] BIT              NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    [CountryID]            INT              NULL
);


GO

