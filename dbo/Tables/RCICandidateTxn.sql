CREATE TABLE [dbo].[RCICandidateTxn] (
    [RCICandidateTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RCICandidateID]    INT              NOT NULL,
    [RequirementID]     INT              NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_RCICandidateTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RCICandididateTxn] PRIMARY KEY CLUSTERED ([RCICandidateTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RCICandididateTxn_RCICandididate] FOREIGN KEY ([RCICandidateID]) REFERENCES [dbo].[RCICandidate] ([RCICandidateID]),
    CONSTRAINT [FK_RCICandididateTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [UX_Constraint_RCICandidateID_RequirementID] UNIQUE NONCLUSTERED ([RCICandidateID] ASC, [RequirementID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

