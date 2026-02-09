CREATE TABLE [dbo].[CandidateAppliedBySupportProviderTxn] (
    [CandidateAppliedBySupportProviderTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SupportProviderID]                      INT              NOT NULL,
    [SelectionID]                            INT              NOT NULL,
    [ApproveDeclineBy]                       INT              NULL,
    [CreatedDate]                            DATETIME         NULL,
    [LinkID]                                 UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateAppliedBySupportProviderTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateAppliedBySupportProviderTxn_Selection] FOREIGN KEY ([SelectionID]) REFERENCES [dbo].[Selection] ([SelectionID]),
    CONSTRAINT [FK_CandidateAppliedBySupportProviderTxn_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

