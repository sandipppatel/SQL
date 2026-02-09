CREATE TABLE [dbo].[TerminateProcessToAdpTxn] (
    [TerminateProcessToAdpTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [OfferAcceptedID]            INT              NOT NULL,
    [CreatedBy]                  INT              NULL,
    [CreatedDate]                DATETIME         NOT NULL,
    [AssociateOID]               VARCHAR (50)     NOT NULL,
    [StatusID]                   INT              NOT NULL,
    [PositionID]                 VARCHAR (50)     NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TerminateProcessToAdpTxn] PRIMARY KEY CLUSTERED ([TerminateProcessToAdpTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TerminateProcessToAdpTxn_TerminateProcessToAdpTxn] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID])
);


GO

