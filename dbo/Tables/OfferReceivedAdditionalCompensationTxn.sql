CREATE TABLE [dbo].[OfferReceivedAdditionalCompensationTxn] (
    [OfferReceivedAdditionalCompensationTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [OfferReceivedInformationID]               INT              NOT NULL,
    [FulfillDate]                              DATETIME         NULL,
    [PayRateAmount]                            NUMERIC (9, 2)   NULL,
    [Notes]                                    VARCHAR (500)    NULL,
    [CreatedBy]                                INT              NULL,
    [CreatedDate]                              DATETIME         CONSTRAINT [DF_OfferReceivedAdditionalCompensationTxn_CreatedDate] DEFAULT (getdate()) NULL,
    [CompanayID]                               INT              NULL,
    [CompanyID]                                INT              NULL,
    [AdditionalCompensationID]                 INT              NULL,
    [LinkID]                                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferReceivedAdditionalCompensationTxn] PRIMARY KEY CLUSTERED ([OfferReceivedAdditionalCompensationTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([OfferReceivedInformationID]) REFERENCES [dbo].[OfferReceivedInformation] ([OfferReceivedInformationID]),
    CONSTRAINT [FK_OfferReceivedAdditionalCompensationTxn_AdditionalCompensationMaster] FOREIGN KEY ([AdditionalCompensationID]) REFERENCES [dbo].[AdditionalCompensationMaster] ([AdditionalCompensationID])
);


GO

