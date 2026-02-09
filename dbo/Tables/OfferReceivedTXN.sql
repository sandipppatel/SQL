CREATE TABLE [dbo].[OfferReceivedTXN] (
    [OfferReceivedTXNID]  INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [MultipleSelectionID] INT              NOT NULL,
    [OfferReceivedID]     INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_OfferReceivedTXN_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferReceivedTXN] PRIMARY KEY CLUSTERED ([OfferReceivedTXNID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_OfferReceivedTXN_MultipleSelection] FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID]),
    CONSTRAINT [FK_OfferReceivedTXN_OfferReceivedMaster] FOREIGN KEY ([OfferReceivedID]) REFERENCES [dbo].[OfferReceivedMaster] ([OfferReceivedID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_MultipleSelectionID]
    ON [dbo].[OfferReceivedTXN]([MultipleSelectionID] ASC)
    INCLUDE([OfferReceivedID]) WITH (FILLFACTOR = 90);


GO

