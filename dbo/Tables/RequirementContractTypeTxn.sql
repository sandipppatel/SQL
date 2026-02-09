CREATE TABLE [dbo].[RequirementContractTypeTxn] (
    [RequirementContractTypeTxnId] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]                INT              NOT NULL,
    [ContractTypeID]               INT              NOT NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_RequirementContractTypeTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementContractTypeTxn] PRIMARY KEY CLUSTERED ([RequirementContractTypeTxnId] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementContractTypeTxn_ContractTypeMaster] FOREIGN KEY ([ContractTypeID]) REFERENCES [dbo].[ContractTypeMaster] ([ContractTypeID]),
    CONSTRAINT [FK_RequirementContractTypeTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementContractTypeTxn_RequirementID]
    ON [dbo].[RequirementContractTypeTxn]([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

