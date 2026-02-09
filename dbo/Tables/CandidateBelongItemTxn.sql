CREATE TABLE [dbo].[CandidateBelongItemTxn] (
    [CandidateBelongItemTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [OfferAcceptedID]          INT              NOT NULL,
    [CandidateID]              INT              NOT NULL,
    [KeyText]                  VARCHAR (50)     NOT NULL,
    [KeyValue]                 VARCHAR (500)    NOT NULL,
    [CreatedBy]                INT              NOT NULL,
    [CreatedDate]              DATETIME         NOT NULL,
    [CompanyID]                TINYINT          NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateBelongItemTxn] PRIMARY KEY CLUSTERED ([CandidateBelongItemTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateBelongItemTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateBelongItemTxn_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID])
);


GO

