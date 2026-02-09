CREATE TABLE [dbo].[RequirementRate_backup09March2023] (
    [RequirementRateID]            INT              IDENTITY (1, 1) NOT NULL,
    [BillRateFromClient]           NUMERIC (9, 2)   NULL,
    [PayRateToCandidate]           NUMERIC (9, 2)   NULL,
    [PayRateTypeID]                INT              NULL,
    [RequirementID]                INT              NOT NULL,
    [CompanyID]                    TINYINT          NOT NULL,
    [BillRateFromClientCurrencyID] INT              NULL,
    [PayRateToCandidateCurrencyID] INT              NULL,
    [Commission]                   INT              NULL,
    [MinPayRate]                   NUMERIC (9, 2)   NULL,
    [MaxPayRate]                   NUMERIC (9, 2)   NULL,
    [PayRateComments]              VARCHAR (500)    NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL
);


GO

