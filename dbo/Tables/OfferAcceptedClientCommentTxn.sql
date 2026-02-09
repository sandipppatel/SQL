CREATE TABLE [dbo].[OfferAcceptedClientCommentTxn] (
    [OfferAcceptedClientCommentTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientComments]                  VARCHAR (MAX)    NOT NULL,
    [OfferAcceptedID]                 INT              NOT NULL,
    [CreatedBy]                       INT              NOT NULL,
    [CreatedDate]                     DATETIME         NOT NULL,
    [CompanyID]                       TINYINT          NOT NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferAcceptedClientCommentTxn] PRIMARY KEY CLUSTERED ([OfferAcceptedClientCommentTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_OfferAcceptedClientCommentTxn_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID])
);


GO

