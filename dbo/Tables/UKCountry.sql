CREATE TABLE [dbo].[UKCountry] (
    [CountryCode] VARCHAR (150)    NULL,
    [CountryName] VARCHAR (150)    NULL,
    [UKCountryID] INT              IDENTITY (1, 1) NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([UKCountryID] ASC) WITH (FILLFACTOR = 90)
);


GO

