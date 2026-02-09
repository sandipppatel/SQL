CREATE TABLE [dbo].[JobAlertTxn] (
    [JobAlertTxnID]       INT              IDENTITY (1, 1) NOT NULL,
    [JobAlertMasterID]    INT              NULL,
    [RequirementID]       INT              NULL,
    [IsSent]              BIT              NULL,
    [Score]               DECIMAL (5, 2)   NULL,
    [CreatedDate]         DATETIME         DEFAULT (getdate()) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    [CandidateJobAlertID] INT              NULL,
    [RequirementSourceID] INT              NULL,
    CONSTRAINT [PK_JobAlertTxn] PRIMARY KEY CLUSTERED ([JobAlertTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_JobAlertTxn_CandidateJobAlert] FOREIGN KEY ([CandidateJobAlertID]) REFERENCES [dbo].[CandidateJobAlert] ([CandidateJobAlertID]),
    CONSTRAINT [FK_JobAlertTxn_JobAlertMaster] FOREIGN KEY ([JobAlertMasterID]) REFERENCES [dbo].[JobAlertMaster] ([JobAlertMasterID])
);


GO

