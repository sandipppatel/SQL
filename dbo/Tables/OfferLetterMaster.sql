CREATE TABLE [dbo].[OfferLetterMaster] (
    [OfferLetterID]     INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [OfferLetterName]   VARCHAR (100)    NOT NULL,
    [OfferLetterNote]   VARCHAR (MAX)    NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_OfferLetterMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsActive]          BIT              CONSTRAINT [DF_OfferLetterMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [OfferLetterTypeID] INT              NOT NULL,
    [CountryID]         INT              DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferLetterMaster] PRIMARY KEY CLUSTERED ([OfferLetterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_OfferLetterMaster_OfferLetterType] FOREIGN KEY ([OfferLetterTypeID]) REFERENCES [dbo].[OfferLetterType] ([OfferLetterTypeID])
);


GO

