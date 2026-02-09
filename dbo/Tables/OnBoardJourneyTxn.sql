CREATE TABLE [dbo].[OnBoardJourneyTxn] (
    [OnBorardJourneyTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [OfferAcceptedID]      INT              NOT NULL,
    [OnboardJourneyID]     INT              NOT NULL,
    [Comment]              VARCHAR (250)    NULL,
    [UserID]               INT              NOT NULL,
    [CreatedDate]          DATETIME         NOT NULL,
    [CompanyID]            INT              NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OnBoardJourneyTxn] PRIMARY KEY CLUSTERED ([OnBorardJourneyTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_OnBoardJourneyTxn_CompanyMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID]),
    CONSTRAINT [FK_OnBoardJourneyTxn_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID]),
    CONSTRAINT [FK_OnBoardJourneyTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

