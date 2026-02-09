CREATE TABLE [dbo].[Selection] (
    [SelectionID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateID]   INT              NOT NULL,
    [PriorityID]    INT              NOT NULL,
    [RequirementID] INT              NOT NULL,
    [SelectionDate] DATETIME         NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_Selection_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SelectionID] PRIMARY KEY CLUSTERED ([SelectionID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_Selection_AssessmentPriority] FOREIGN KEY ([PriorityID]) REFERENCES [dbo].[PriorityMaster] ([PriorityID]),
    CONSTRAINT [FK_Selection_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_Selection_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [UX_Constraint_CandidateID_RequirementID] UNIQUE NONCLUSTERED ([CandidateID] DESC, [RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [IX_Selection_SelectionID]
    ON [dbo].[Selection]([SelectionID] DESC, [CompanyID] ASC)
    INCLUDE([RequirementID], [CandidateID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_Selection_RequirementID]
    ON [dbo].[Selection]([RequirementID] DESC, [CompanyID] ASC)
    INCLUDE([SelectionID], [CandidateID], [PriorityID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

