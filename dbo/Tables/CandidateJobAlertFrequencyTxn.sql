CREATE TABLE [dbo].[CandidateJobAlertFrequencyTxn] (
    [CandidateJobAlertFrequencyTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateJobAlertID]             INT              NOT NULL,
    [Frequency]                       VARCHAR (50)     NOT NULL,
    [FrequencyDay]                    VARCHAR (50)     NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateJobAlertFrequencyTxn] PRIMARY KEY CLUSTERED ([CandidateJobAlertFrequencyTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateJobAlertFrequencyTxn_CandidateJobAlert] FOREIGN KEY ([CandidateJobAlertID]) REFERENCES [dbo].[CandidateJobAlert] ([CandidateJobAlertID])
);


GO

