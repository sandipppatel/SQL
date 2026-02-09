CREATE TABLE [dbo].[SupportProviderCandidateAssignTxn] (
    [SupportProviderCandidateAssignTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                         INT              NOT NULL,
    [UserID]                              INT              NOT NULL,
    [CandidateAssignDate]                 DATETIME         CONSTRAINT [DF_SupportProviderCandidateAssignTxn_CandidateAssignDate] DEFAULT (getdate()) NOT NULL,
    [IsCandidateAssignActive]             BIT              CONSTRAINT [DF_SupportProviderCandidateAssignTxn_IsCandidateAssignActive] DEFAULT ((1)) NOT NULL,
    [CreatedBy]                           INT              NOT NULL,
    [CreatedDate]                         DATETIME         NOT NULL,
    [ModifiedBy]                          INT              NULL,
    [ModifiedDate]                        DATETIME         NULL,
    [SupportProviderID]                   INT              NULL,
    [LinkID]                              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderCandidateAssignTxn] PRIMARY KEY CLUSTERED ([SupportProviderCandidateAssignTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SupportProviderCandidateAssignTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_SupportProviderCandidateAssignTxn_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

