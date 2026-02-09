CREATE TABLE [dbo].[OfferReceivedInformation] (
    [OfferReceivedInformationID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [OfferReceivedID]            INT              NOT NULL,
    [OfferReceivedStartDate]     DATETIME         NOT NULL,
    [OfferReceivedEndDate]       DATETIME         NULL,
    [BillRateFromClient]         NUMERIC (9, 2)   NULL,
    [PayRateToCandidate]         NUMERIC (9, 2)   NULL,
    [PayRateTypeID]              INT              NOT NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_OfferReceivedInformation_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [EmailForNegotiation]        VARCHAR (255)    NULL,
    [PhoneForNegotiation]        VARCHAR (15)     NULL,
    [WorkDuration]               VARCHAR (50)     NULL,
    [ClientHiringManagerID]      INT              NULL,
    [AccountManagerID]           INT              NULL,
    [CurrencyID]                 INT              NULL,
    [PayTypeID]                  INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferReceivedInformation] PRIMARY KEY CLUSTERED ([OfferReceivedInformationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    FOREIGN KEY ([AccountManagerID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    FOREIGN KEY ([AccountManagerID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    FOREIGN KEY ([ClientHiringManagerID]) REFERENCES [dbo].[ClientHiringManagerMaster] ([ClientHiringManagerID]),
    FOREIGN KEY ([ClientHiringManagerID]) REFERENCES [dbo].[ClientHiringManagerMaster] ([ClientHiringManagerID]),
    FOREIGN KEY ([CurrencyID]) REFERENCES [dbo].[CurrencyMaster] ([CurrencyID]),
    FOREIGN KEY ([CurrencyID]) REFERENCES [dbo].[CurrencyMaster] ([CurrencyID]),
    CONSTRAINT [FK_OfferReceivedInformation_OfferReceivedMaster] FOREIGN KEY ([OfferReceivedID]) REFERENCES [dbo].[OfferReceivedMaster] ([OfferReceivedID]),
    CONSTRAINT [FK_OfferReceivedInformation_PayRateTypeMaster] FOREIGN KEY ([PayRateTypeID]) REFERENCES [dbo].[PayRateTypeMaster] ([PayRateTypeID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_OfferReceivedID]
    ON [dbo].[OfferReceivedInformation]([OfferReceivedID] ASC)
    INCLUDE([OfferReceivedStartDate], [OfferReceivedEndDate], [BillRateFromClient], [PayRateToCandidate], [PayRateTypeID]) WITH (FILLFACTOR = 90);


GO

