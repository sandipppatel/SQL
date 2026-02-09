CREATE TABLE [dbo].[CandidateSpouseInfo] (
    [CandidateSpouseInfoID] INT              IDENTITY (1, 1) NOT NULL,
    [DependentName]         VARCHAR (250)    NOT NULL,
    [DOB]                   VARCHAR (250)    NULL,
    [SSN]                   VARCHAR (250)    NULL,
    [CandidatePlanTxnID]    INT              NULL,
    [CreatedDate]           DATETIME         CONSTRAINT [DF_CandidateSpouseInfo_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [Gender]                VARCHAR (250)    NULL,
    [SSNText]               VARCHAR (250)    NULL,
    [DOBText]               VARCHAR (250)    NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateSpouseInfo] PRIMARY KEY CLUSTERED ([CandidateSpouseInfoID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

