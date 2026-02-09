CREATE TABLE [dbo].[RequirementPointsTxn] (
    [RequirementPointsID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [Points]              DECIMAL (5, 2)   NOT NULL,
    [RequirementID]       INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_RequirementPointsTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementPointsTxn] PRIMARY KEY CLUSTERED ([RequirementPointsID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementPointsTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementPointsTxn_RequirementID]
    ON [dbo].[RequirementPointsTxn]([RequirementID] ASC)
    INCLUDE([RequirementPointsID], [Points]) WITH (FILLFACTOR = 90);


GO

