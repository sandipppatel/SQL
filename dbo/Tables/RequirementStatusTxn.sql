CREATE TABLE [dbo].[RequirementStatusTxn] (
    [RequirementStatusID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [StatusID]            INT              NOT NULL,
    [RequirementID]       INT              NOT NULL,
    [ModifiedStatusDate]  DATETIME         NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_RequirementStatusTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementStatusTxn] PRIMARY KEY CLUSTERED ([RequirementStatusID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementStatusTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementStatusTxn_StatusMaster] FOREIGN KEY ([StatusID]) REFERENCES [dbo].[StatusMaster] ([StatusID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementStatusTxn_RequirementID]
    ON [dbo].[RequirementStatusTxn]([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementStatusTxn_StatusID]
    ON [dbo].[RequirementStatusTxn]([StatusID] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

