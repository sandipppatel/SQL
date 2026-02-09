CREATE TABLE [dbo].[EmploymentMasterCandidateLogTxn] (
    [EmploymentMasterCandidateLogTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentMasterID]                INT              NOT NULL,
    [OldCandidateID]                    INT              NOT NULL,
    [CandidateMergeTxnID]               INT              NOT NULL,
    [CreatedBy]                         INT              NULL,
    [CreatedDate]                       DATETIME         NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentMasterCandidateLogTxn] PRIMARY KEY CLUSTERED ([EmploymentMasterCandidateLogTxnID] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_EmploymentMasterCandidateLogTxn_EmploymentMaster] FOREIGN KEY ([EmploymentMasterID]) REFERENCES [dbo].[EmploymentMaster] ([EmploymentMasterID])
);


GO

