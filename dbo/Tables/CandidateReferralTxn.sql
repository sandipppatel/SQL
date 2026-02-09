CREATE TABLE [dbo].[CandidateReferralTxn] (
    [CandidateReferralTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]            INT              NOT NULL,
    [ReferralByCandidateID]  NCHAR (10)       NOT NULL,
    [RequirementID]          INT              NOT NULL,
    [CompanyID]              INT              CONSTRAINT [DF_CandidateReferralTxn_CompanyID] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateReferralTxn] PRIMARY KEY CLUSTERED ([CandidateReferralTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

