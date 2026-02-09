CREATE TABLE [dbo].[OfferAcceptedCommentTxn] (
    [OfferAcceptedCommentTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [Comments]                  VARCHAR (MAX)    NOT NULL,
    [OfferAcceptedID]           INT              NOT NULL,
    [CreatedBy]                 INT              NOT NULL,
    [CreatedDate]               DATETIME         NOT NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_OfferAcceptedCommentTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferAcceptedCommentTxn] PRIMARY KEY CLUSTERED ([OfferAcceptedCommentTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_OfferAcceptedCommentTxn_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID]),
    CONSTRAINT [FK_OfferAcceptedCommentTxn_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_OfferAcceptedID]
    ON [dbo].[OfferAcceptedCommentTxn]([OfferAcceptedID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

