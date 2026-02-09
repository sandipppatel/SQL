CREATE TABLE [dbo].[OnBoardingExecutiveTxn] (
    [OnBoardingExecutiveTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]                   INT              NOT NULL,
    [OfferAcceptedID]          INT              NOT NULL,
    [CreatedBy]                INT              NOT NULL,
    [CreatedDate]              DATETIME         CONSTRAINT [DF_OnBoardingExecutiveTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]               INT              NULL,
    [ModifiedDate]             DATETIME         NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_OnBoardingExecutiveTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OnBoardingExecutiveTxn] PRIMARY KEY CLUSTERED ([OnBoardingExecutiveTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_OnBoardingExecutiveTxn_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID]),
    CONSTRAINT [FK_OnBoardingExecutiveTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    UNIQUE NONCLUSTERED ([OfferAcceptedID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

