CREATE TABLE [dbo].[RequirementAssignTxn] (
    [RequirementAssignID]         INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]               INT              NOT NULL,
    [UserID]                      INT              NOT NULL,
    [RequirementAssignDate]       DATETIME         CONSTRAINT [DF_RequirementAssignTxn_RequirementAssignDate] DEFAULT (getdate()) NULL,
    [IsRequirementAssignedActive] BIT              NOT NULL,
    [PriorityID]                  INT              NOT NULL,
    [CreatedBy]                   INT              NULL,
    [CreatedDate]                 DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                  INT              NULL,
    [ModifiedDate]                DATETIME         NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_RequirementAssignTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [SmartRank]                   INT              NULL,
    [IsPrimary]                   BIT              NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementAssignTxn] PRIMARY KEY CLUSTERED ([RequirementAssignID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fk_RequirementAssignTxn_prioritymaster] FOREIGN KEY ([PriorityID]) REFERENCES [dbo].[PriorityMaster] ([PriorityID]),
    CONSTRAINT [FK_RequirementAssignTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [fk_RequirementAssignTxn_Usermaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementAssignTxn_RequirementAssignDate]
    ON [dbo].[RequirementAssignTxn]([RequirementAssignDate] DESC)
    INCLUDE([UserID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementAssignTxn_UserID]
    ON [dbo].[RequirementAssignTxn]([UserID] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementAssignTxn_RequirementID]
    ON [dbo].[RequirementAssignTxn]([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementAssignTxn_UserID_IsRequirementAssignedActive]
    ON [dbo].[RequirementAssignTxn]([IsRequirementAssignedActive] ASC, [UserID] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

