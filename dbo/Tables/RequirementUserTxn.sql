CREATE TABLE [dbo].[RequirementUserTxn] (
    [RequirementUserTxnID]       INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]              INT              NULL,
    [RequirementManager]         INT              NULL,
    [TeamLead]                   INT              NULL,
    [ResourceCoordinator]        INT              NULL,
    [AccountManager]             INT              NULL,
    [IsTLApproved]               BIT              CONSTRAINT [DF_RequirementUserTxn_IsTLApproved] DEFAULT ((0)) NOT NULL,
    [IsRCApproved]               BIT              CONSTRAINT [DF_RequirementUserTxn_IsRCApproved] DEFAULT ((0)) NOT NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_RequirementUserTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [SDMID]                      INT              NULL,
    [DSDID]                      INT              NULL,
    [CreatedBy]                  INT              NULL,
    [CreatedDate]                DATETIME         DEFAULT (getdate()) NULL,
    [ModifiedBy]                 INT              NULL,
    [ModifiedDate]               DATETIME         NULL,
    [RecruitingManager]          INT              NULL,
    [RecruitingLead]             INT              NULL,
    [DirectorFulfillmentID]      INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    [TimesheetApprovalMailFwdID] NVARCHAR (1000)  NULL,
    CONSTRAINT [PK_RequirementUserTxn] PRIMARY KEY CLUSTERED ([RequirementUserTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementUserTxn_RequirementMaster] FOREIGN KEY ([RequirementUserTxnID]) REFERENCES [dbo].[RequirementUserTxn] ([RequirementUserTxnID]),
    CONSTRAINT [FK_RequirementUserTxn_RequirementMaster1] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_esourceCoordinator]
    ON [dbo].[RequirementUserTxn]([ResourceCoordinator] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementUserTxn_AccountManager]
    ON [dbo].[RequirementUserTxn]([AccountManager] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementUserTxn_IsTLApproved_IsRCApproved]
    ON [dbo].[RequirementUserTxn]([IsTLApproved] ASC, [IsRCApproved] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 85, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementUserTxn_SDMID]
    ON [dbo].[RequirementUserTxn]([SDMID] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementUserTxn_RequirementID]
    ON [dbo].[RequirementUserTxn]([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementUserTxn_TeamLead]
    ON [dbo].[RequirementUserTxn]([TeamLead] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

