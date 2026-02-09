CREATE TABLE [dbo].[CandidateBenefitsDeclinationInfo] (
    [DeclineCarrierInfoID] INT              IDENTITY (1, 1) NOT NULL,
    [CarrierID]            VARCHAR (50)     NULL,
    [CarrierName]          VARCHAR (255)    NULL,
    [CandidatePlanTxnID]   INT              NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateBenefitsDeclinationInfo] PRIMARY KEY CLUSTERED ([DeclineCarrierInfoID] ASC) WITH (FILLFACTOR = 90)
);


GO

