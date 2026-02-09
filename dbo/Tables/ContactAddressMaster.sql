CREATE TABLE [dbo].[ContactAddressMaster] (
    [ContactAddressID] INT              IDENTITY (1, 1) NOT NULL,
    [ContactAddress]   VARCHAR (500)    NULL,
    [CountryID]        INT              NULL,
    [Phone]            VARCHAR (15)     NULL,
    [Email]            VARCHAR (200)    NULL,
    [IsActive]         BIT              NULL,
    [CreatedDate]      DATETIME         NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [FK_ContactAddressMaster_CountryMaster] FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID])
);


GO

