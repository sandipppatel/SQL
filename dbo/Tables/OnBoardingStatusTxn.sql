CREATE TABLE [dbo].[OnBoardingStatusTxn] (
    [OnBoardingStatusTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [OnBoardingStatusID]    INT              NULL,
    [OfferAcceptedID]       INT              NULL,
    [CreatedBy]             INT              NULL,
    [CreatedDate]           DATETIME         CONSTRAINT [DF_OnBoardingStatusTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]            INT              NULL,
    [ModifiedDate]          DATETIME         NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_OnBoardingStatusTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OnBoardingStatusTxn] PRIMARY KEY CLUSTERED ([OnBoardingStatusTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_OnBoardingStatusTxn_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID]),
    CONSTRAINT [FK_OnBoardingStatusTxn_OnBoardingStatusMaster] FOREIGN KEY ([OnBoardingStatusID]) REFERENCES [dbo].[OnBoardingStatusMaster] ([OnBoardingStatusID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_OnBoardingStatusID]
    ON [dbo].[OnBoardingStatusTxn]([OnBoardingStatusID] ASC)
    INCLUDE([OfferAcceptedID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_OfferAcceptedID]
    ON [dbo].[OnBoardingStatusTxn]([OfferAcceptedID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

