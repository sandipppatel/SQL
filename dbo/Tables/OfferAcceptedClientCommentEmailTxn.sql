CREATE TABLE [dbo].[OfferAcceptedClientCommentEmailTxn] (
    [OfferAcceptedClientCommentEmailTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [EmialToCandidateID]                   INT              NOT NULL,
    [OfferAcceptedID]                      INT              NOT NULL,
    [CompanyID]                            TINYINT          NOT NULL,
    [SendDate]                             DATETIME         NOT NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferAcceptedClientCommentEmailTxn] PRIMARY KEY CLUSTERED ([OfferAcceptedClientCommentEmailTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_OfferAcceptedClientCommentEmailTxn_EmailToCandidate] FOREIGN KEY ([EmialToCandidateID]) REFERENCES [dbo].[EmailToCandidate] ([EmailToCandidateID]),
    CONSTRAINT [FK_OfferAcceptedClientCommentEmailTxn_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID])
);


GO

