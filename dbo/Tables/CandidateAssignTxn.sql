CREATE TABLE [dbo].[CandidateAssignTxn] (
    [CandidateAssignTxnID]    INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]             INT              NOT NULL,
    [UserID]                  INT              NOT NULL,
    [CandidateAssignDate]     DATETIME         CONSTRAINT [DF_CandidateAssignTxn_CandidateAssignDate] DEFAULT (getdate()) NOT NULL,
    [IsCandidateAssignActive] BIT              CONSTRAINT [DF_CandidateAssignTxn_IsCandidateAssignActive] DEFAULT ((1)) NOT NULL,
    [CreatedBy]               INT              NOT NULL,
    [CreatedDate]             DATETIME         CONSTRAINT [DF_CandidateAssignTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]              INT              NULL,
    [ModifiedDate]            DATETIME         NULL,
    [CompanyID]               INT              DEFAULT ((1)) NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateAssignTxn] PRIMARY KEY CLUSTERED ([CandidateAssignTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

