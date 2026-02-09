CREATE TABLE [dbo].[CandidateRequirementActivityTxn] (
    [CandidateRequirementActivityTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                       INT              NOT NULL,
    [RequirementID]                     INT              NULL,
    [JobActivityTypeID]                 TINYINT          NOT NULL,
    [JobActivityDate]                   DATETIME         CONSTRAINT [DF_CandidateRequirementActivityTxn_JobActivityDate] DEFAULT (getdate()) NOT NULL,
    [CompanyID]                         TINYINT          CONSTRAINT [DF_CandidateRequirementActivityTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [ResumeID]                          INT              NULL,
    [RecruiterNotes]                    VARCHAR (1024)   NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    [IsActive]                          BIT              NULL,
    [JobcollectionID]                   BIGINT           NULL,
    CONSTRAINT [PK_CandidateRequirementActivityTxn] PRIMARY KEY CLUSTERED ([CandidateRequirementActivityTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateRequirementActivityTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateRequirementActivityTxn_CandidateResume] FOREIGN KEY ([ResumeID]) REFERENCES [dbo].[CandidateResume] ([ResumeID]),
    CONSTRAINT [FK_CandidateRequirementActivityTxn_JobActivityType] FOREIGN KEY ([JobActivityTypeID]) REFERENCES [dbo].[JobActivityType] ([JobActivityTypeID]),
    CONSTRAINT [FK_CandidateRequirementActivityTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateRequirementActivityTxn_CandidateID_JobActivityTypeID]
    ON [dbo].[CandidateRequirementActivityTxn]([CandidateID] ASC, [JobActivityTypeID] ASC);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateID_RequirementID_JobActivityTypeID]
    ON [dbo].[CandidateRequirementActivityTxn]([CandidateID] ASC, [RequirementID] ASC, [JobActivityTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

