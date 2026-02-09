CREATE TABLE [dbo].[OfferacceptedmasterLog] (
    [OfferAcceptedMasterLogID] INT              IDENTITY (1, 1) NOT NULL,
    [OfferAcceptedID]          INT              NOT NULL,
    [OfferAcceptedStartDate]   DATETIME         NULL,
    [OfferAcceptedEndDate]     DATETIME         NULL,
    [BillRateFromClient]       DECIMAL (18, 2)  NULL,
    [PayRateToCandidate]       DECIMAL (18, 2)  NULL,
    [HiringStatusID]           INT              NULL,
    [ContractTypeID]           INT              NULL,
    [Comment]                  VARCHAR (2000)   NULL,
    [CreatedBy]                INT              NULL,
    [CreatedDate]              DATETIME         NULL,
    [ModifiedBy]               INT              NULL,
    [ModifiedDate]             DATETIME         NULL,
    [SourceComment]            VARCHAR (100)    NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL
);


GO

