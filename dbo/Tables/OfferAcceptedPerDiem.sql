CREATE TABLE [dbo].[OfferAcceptedPerDiem] (
    [OfferAcceptedPerDiemID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [OfferAcceptedID]        INT              NOT NULL,
    [PerDiemAmount]          NUMERIC (9, 2)   NULL,
    [CompanyID]              TINYINT          CONSTRAINT [DF_OfferAcceptedPerDiem_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferAcceptedPerDiem] PRIMARY KEY CLUSTERED ([OfferAcceptedPerDiemID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_OfferAcceptedPerDiem_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID])
);


GO

