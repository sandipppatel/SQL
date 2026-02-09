CREATE TABLE [dbo].[RequirementSubClientTxn] (
    [RequirementSubClientID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SubClientID]            INT              NOT NULL,
    [RequirementID]          INT              NOT NULL,
    [CompanyID]              TINYINT          CONSTRAINT [DF_RequirementSubClientTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementSubClientTxn] PRIMARY KEY CLUSTERED ([RequirementSubClientID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementSubClientTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementSubClientTxn_SubClient] FOREIGN KEY ([SubClientID]) REFERENCES [dbo].[SubClient] ([SubClientID])
);


GO

