CREATE TABLE [dbo].[OnboardProcessToAdpTxn] (
    [OnboardProcessTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [OfferAcceptedID]     INT              NOT NULL,
    [ApplicantID]         VARCHAR (50)     NULL,
    [AssociateOID]        VARCHAR (50)     NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OnboardProcessToAdpTxn] PRIMARY KEY CLUSTERED ([OnboardProcessTxnID] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_OnboardProcessToAdpTxn_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID])
);


GO

