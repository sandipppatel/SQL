CREATE TABLE [dbo].[OfferReceivedCommentTxn] (
    [OfferReceivedCommentTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [Comments]                  VARCHAR (MAX)    NOT NULL,
    [OfferReceivedID]           INT              NOT NULL,
    [CreatedBy]                 INT              NOT NULL,
    [CreatedDate]               DATETIME         NOT NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_OfferReceivedCommentTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferReceivedCommentTxn] PRIMARY KEY CLUSTERED ([OfferReceivedCommentTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_OfferReceivedCommentTxn_OfferReceivedMaster] FOREIGN KEY ([OfferReceivedID]) REFERENCES [dbo].[OfferReceivedMaster] ([OfferReceivedID]),
    CONSTRAINT [FK_OfferReceivedCommentTxn_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

