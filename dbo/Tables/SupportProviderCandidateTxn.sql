CREATE TABLE [dbo].[SupportProviderCandidateTxn] (
    [SupportProviderCandidateTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SupportProviderCandidateID]    INT              NOT NULL,
    [StatusID]                      INT              NOT NULL,
    [ApproveDeclineBy]              INT              NULL,
    [ApproveDeclineDate]            DATETIME         NULL,
    [Description]                   VARCHAR (255)    NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SupportProviderCandidateTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([SupportProviderCandidateID]) REFERENCES [dbo].[SupportProviderCandidate] ([SupportProviderCandidateID])
);


GO

