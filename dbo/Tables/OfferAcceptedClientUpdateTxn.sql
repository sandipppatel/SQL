CREATE TABLE [dbo].[OfferAcceptedClientUpdateTxn] (
    [OfferAcceptedClientUpdateTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [OfferAcceptedID]                INT              NOT NULL,
    [CompanyID]                      TINYINT          NOT NULL,
    [IsDocumentComplete]             INT              NULL,
    [IsCriminalComplete]             INT              NULL,
    [IsDrugTestComplete]             INT              NULL,
    [IsEmploymentComplete]           INT              NULL,
    [IsEducationComplete]            INT              NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferAcceptedClientUpdateTxn] PRIMARY KEY CLUSTERED ([OfferAcceptedClientUpdateTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_OfferAcceptedClientUpdateTxn_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID])
);


GO

