CREATE TABLE [dbo].[CandidatePlanTxn] (
    [CandidatePlanTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]        INT              NOT NULL,
    [SelectionID]        INT              NULL,
    [InsurancePlanID]    INT              NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_CandidatePlanTxn_CompanyID] DEFAULT ((1)) NOT NULL,
    [CreatedDate]        DATETIME         CONSTRAINT [DF_CandidatePlanTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [IsEnrollorDecline]  BIT              NULL,
    [Year]               INT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidatePlanTxn] PRIMARY KEY CLUSTERED ([CandidatePlanTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

