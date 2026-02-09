CREATE TYPE [dbo].[TT_SC_OfferReceivedAdditionalCompensationTxn] AS TABLE (
    [OfferReceivedAdditionalCompensationTxnID] INT            NULL,
    [OfferReceivedInformationID]               INT            NULL,
    [FulfillDate]                              DATETIME       NULL,
    [PayRateAmount]                            NUMERIC (9, 2) NULL,
    [Notes]                                    VARCHAR (500)  NULL,
    [CreatedBy]                                INT            NULL,
    [CompanyID]                                INT            NULL,
    [AdditionalCompensationID]                 INT            NULL);


GO

