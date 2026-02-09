CREATE TABLE [dbo].[OfferAcceptedTXN] (
    [OfferAcceptedTXNID]  INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [MultipleSelectionID] INT              NOT NULL,
    [OfferAcceptedID]     INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_OfferAcceptedTXN_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferAcceptedTXN] PRIMARY KEY CLUSTERED ([OfferAcceptedTXNID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_OfferAcceptedTXN_MultipleSelection] FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID]),
    CONSTRAINT [FK_OfferAcceptedTXN_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_OfferAcceptedTxn_MultipleSelectionID]
    ON [dbo].[OfferAcceptedTXN]([MultipleSelectionID] DESC)
    INCLUDE([OfferAcceptedID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

