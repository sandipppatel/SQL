CREATE TABLE [dbo].[JobLevelTxn] (
    [JobLevelTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID] INT              NOT NULL,
    [JobLevelID]    INT              NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobLevelTxn] PRIMARY KEY CLUSTERED ([JobLevelTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_JobLevelTxn_JobLevelMaster] FOREIGN KEY ([JobLevelID]) REFERENCES [dbo].[JobLevelMaster] ([JobLevelID]),
    CONSTRAINT [FK_JobLevelTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

