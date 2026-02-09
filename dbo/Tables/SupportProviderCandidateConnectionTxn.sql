CREATE TABLE [dbo].[SupportProviderCandidateConnectionTxn] (
    [SupportProviderCandidateConnectionTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SupportProviderCandidateConnectionID]    INT              NOT NULL,
    [StatusID]                                INT              NOT NULL,
    [ApproveDeclineBy]                        INT              NULL,
    [ApproveDeclineDate]                      DATETIME         NULL,
    [Description]                             VARCHAR (255)    NULL,
    [LinkID]                                  UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SupportProviderCandidateConnectionTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SupportProviderCandidateConnectionTxn_SupportProviderCandidateConnection] FOREIGN KEY ([SupportProviderCandidateConnectionID]) REFERENCES [dbo].[SupportProviderCandidateConnection] ([SupportProviderCandidateConnectionID])
);


GO

