CREATE TABLE [dbo].[RateIncreaseRequest] (
    [RateIncreaseRequestID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentOATXNID]       INT              NOT NULL,
    [ContractorName]          VARCHAR (150)    NULL,
    [SupplierName]            VARCHAR (150)    NULL,
    [CurrentManager]          VARCHAR (150)    NULL,
    [CurrentRate]             NUMERIC (18, 2)  NULL,
    [RequestedRate]           NUMERIC (18, 2)  NULL,
    [RateIncreasePercentage]  NUMERIC (18, 2)  NULL,
    [LastRateIncreaseDate]    DATETIME         NULL,
    [Comments]                VARCHAR (1000)   NULL,
    [CreatedDate]             DATETIME         NULL,
    [ModifiedDateByCandidate] DATETIME         NULL,
    [ApprovedOn]              DATETIME         NULL,
    [SendMailToAccountMgr]    BIT              NULL,
    [ApprovedBy]              INT              NULL,
    [RateIncreaseStatus]      INT              NULL,
    [CompanyID]               TINYINT          CONSTRAINT [DF_RateIncreaseRequest_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RateIncreaseRequest] PRIMARY KEY CLUSTERED ([RateIncreaseRequestID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RateIncreaseRequest_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

