CREATE TABLE [dbo].[DEJobCountryMaster] (
    [CountryID]        INT              IDENTITY (1, 1) NOT NULL,
    [CountryName]      VARCHAR (100)    NOT NULL,
    [CountryShortName] VARCHAR (3)      NOT NULL,
    [CompanyID]        INT              NULL,
    [IsActive]         BIT              NULL,
    [CreatedDate]      DATETIME         NOT NULL,
    [CreatedBy]        INT              NULL,
    [ModifiedDate]     DATETIME         NULL,
    [ModifiedBy]       INT              NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    [CountryCode]      VARCHAR (10)     NULL
);


GO

