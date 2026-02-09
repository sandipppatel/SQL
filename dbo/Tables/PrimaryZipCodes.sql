CREATE TABLE [dbo].[PrimaryZipCodes] (
    [Zipcode]             FLOAT (53)       NULL,
    [ZipCodeType]         NVARCHAR (255)   NULL,
    [City]                NVARCHAR (255)   NULL,
    [State]               NVARCHAR (255)   NULL,
    [LocationType]        NVARCHAR (255)   NULL,
    [Lat]                 FLOAT (53)       NULL,
    [Long]                FLOAT (53)       NULL,
    [Location]            NVARCHAR (255)   NULL,
    [Decommisioned]       BIT              NOT NULL,
    [TaxReturnsFiled]     NVARCHAR (255)   NULL,
    [EstimatedPopulation] NVARCHAR (255)   NULL,
    [TotalWages]          NVARCHAR (255)   NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_PrimaryZipCodes_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL
);


GO

