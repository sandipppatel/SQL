CREATE TABLE [dbo].[OfferByCandidateTxn] (
    [OfferByCandidateTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [OfferReceivedID]       INT              NOT NULL,
    [OfferDecisionID]       INT              NOT NULL,
    [Comment]               VARCHAR (500)    NOT NULL,
    [CreatedDate]           DATETIME         NOT NULL,
    [CompanyID]             INT              NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferByCandidateTxn] PRIMARY KEY CLUSTERED ([OfferByCandidateTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_OfferByCandidateTxn_OfferDecisionMaster] FOREIGN KEY ([OfferDecisionID]) REFERENCES [dbo].[OfferDecisionMaster] ([OfferDecisionID]),
    CONSTRAINT [FK_OfferByCandidateTxn_OfferReceivedMaster] FOREIGN KEY ([OfferReceivedID]) REFERENCES [dbo].[OfferReceivedMaster] ([OfferReceivedID])
);


GO

