CREATE TABLE [dbo].[CurrencyMaster] (
    [CurrencyID]                INT              IDENTITY (1, 1) NOT NULL,
    [CountryID]                 INT              NOT NULL,
    [Name]                      NVARCHAR (128)   NOT NULL,
    [Code]                      NVARCHAR (10)    NOT NULL,
    [IsActive]                  BIT              CONSTRAINT [DF_CurrencyMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [CurrencySymbol]            NVARCHAR (20)    NULL,
    [UniqueIdentificationLable] VARCHAR (100)    NULL,
    [ZipCodeLable]              NVARCHAR (50)    NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CurrencyMaster] PRIMARY KEY CLUSTERED ([CurrencyID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CurrencyMaster_CountryMaster] FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID])
);


GO

