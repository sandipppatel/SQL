CREATE TABLE [dbo].[RequirementHiringManagerTxn] (
    [RequirementHiringManagerID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientHiringManagerID]      INT              NOT NULL,
    [RequirementID]              INT              NOT NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_RequirementHiringManagerTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementHiringManagerTxn] PRIMARY KEY CLUSTERED ([RequirementHiringManagerID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fk_RequirementHiringManagerTxn_ClientHiringManagerMaster] FOREIGN KEY ([ClientHiringManagerID]) REFERENCES [dbo].[ClientHiringManagerMaster] ([ClientHiringManagerID]),
    CONSTRAINT [fk_RequirementHiringManagerTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementHiringManagerTxn_RequirementID]
    ON [dbo].[RequirementHiringManagerTxn]([RequirementID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementHiringManagerTxn_ClientHiringManagerID]
    ON [dbo].[RequirementHiringManagerTxn]([ClientHiringManagerID] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 90);


GO

