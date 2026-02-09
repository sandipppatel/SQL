CREATE TABLE [dbo].[OfferLetterType] (
    [OfferLetterTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [OfferLetterTypeText] VARCHAR (100)    NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_OfferLetterType_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferLetterType] PRIMARY KEY CLUSTERED ([OfferLetterTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

