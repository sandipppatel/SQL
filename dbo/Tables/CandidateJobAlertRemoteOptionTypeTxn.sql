CREATE TABLE [dbo].[CandidateJobAlertRemoteOptionTypeTxn] (
    [CandidateJobAlertRemoteOptionTypeTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateJobAlertID]                    INT              NOT NULL,
    [RemoteOptionTypeID]                     INT              NOT NULL,
    [LinkID]                                 UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateJobAlertRemoteOptionTypeTxnID] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_CandidateJobAlertRemoteOptionTypeTxn_CandidateJobAlert] FOREIGN KEY ([CandidateJobAlertID]) REFERENCES [dbo].[CandidateJobAlert] ([CandidateJobAlertID]),
    CONSTRAINT [FK_CandidateJobAlertRemoteOptionTypeTxn_RemoteOptionTypeMaster] FOREIGN KEY ([RemoteOptionTypeID]) REFERENCES [dbo].[RemoteOptionTypeMaster] ([RemoteOptionTypeID])
);


GO

