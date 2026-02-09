CREATE TABLE [dbo].[OfferAcceptedContractTXN] (
    [OfferAcceptedContractTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ContractOrOfferLetter]      VARBINARY (MAX)  NULL,
    [OfferAcceptedID]            INT              NOT NULL,
    [VendorID]                   INT              NULL,
    [ContractTypeID]             INT              NOT NULL,
    [SubContractTypeID]          INT              NOT NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_OfferAcceptedContractTXN_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [PaymentCycleID]             INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferAcceptedContractTXN] PRIMARY KEY CLUSTERED ([OfferAcceptedContractTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_OfferAcceptedContractTXN_OfferAcceptedContractTXN] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID]),
    CONSTRAINT [FK_OfferAcceptedContractTXN_VendorMaster] FOREIGN KEY ([VendorID]) REFERENCES [dbo].[VendorMaster] ([VendorID])
);


GO

CREATE NONCLUSTERED INDEX [IX_OfferAcceptedContractTXN_OfferAcceptedID]
    ON [dbo].[OfferAcceptedContractTXN]([OfferAcceptedID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

