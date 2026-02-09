CREATE TABLE [dbo].[RequirementVMSManager] (
    [VMSManagerID]              INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientContactTxnID]        INT              NOT NULL,
    [RequirementID]             INT              NOT NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_RequirementVMSManager_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsSendRegularUpdatesToVms] TINYINT          NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementVMSManager] PRIMARY KEY CLUSTERED ([VMSManagerID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementVMSManager_ClientContactTxn] FOREIGN KEY ([ClientContactTxnID]) REFERENCES [dbo].[ClientContactTxn] ([ClientContactTxnID]),
    CONSTRAINT [FK_RequirementVMSManager_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementVMSManager_ClientContactTxnID]
    ON [dbo].[RequirementVMSManager]([ClientContactTxnID] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementVMSManager_requirementID]
    ON [dbo].[RequirementVMSManager]([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

