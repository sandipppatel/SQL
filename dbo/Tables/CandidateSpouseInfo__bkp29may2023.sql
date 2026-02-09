CREATE TABLE [dbo].[CandidateSpouseInfo__bkp29may2023] (
    [CandidateSpouseInfoID] INT              IDENTITY (1, 1) NOT NULL,
    [DependentName]         VARCHAR (250)    NOT NULL,
    [DOB]                   VARCHAR (250)    NULL,
    [SSN]                   VARCHAR (250)    NULL,
    [CandidatePlanTxnID]    INT              NULL,
    [CreatedDate]           DATETIME         NOT NULL,
    [Gender]                VARCHAR (250)    NULL,
    [SSNText]               VARCHAR (250)    NULL,
    [DOBText]               VARCHAR (250)    NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL
);


GO

