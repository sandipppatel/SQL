CREATE TABLE [dbo].[SingleSelection] (
    [SingleSelectionID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SelectionID]       INT              NOT NULL,
    [ActionID]          INT              NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_SingleSelection_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SingleSelection] PRIMARY KEY CLUSTERED ([SingleSelectionID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SingleSelection_ActionMaster] FOREIGN KEY ([ActionID]) REFERENCES [dbo].[ActionMaster] ([ActionID]),
    CONSTRAINT [FK_SingleSelection_Selection] FOREIGN KEY ([SelectionID]) REFERENCES [dbo].[Selection] ([SelectionID]),
    CONSTRAINT [UX_Constraint_SingleSelection_SelectionID_ActionID] UNIQUE NONCLUSTERED ([SelectionID] DESC, [ActionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [IX_SingleSelection_ActionID_CompanyID]
    ON [dbo].[SingleSelection]([ActionID] ASC, [CompanyID] ASC)
    INCLUDE([SelectionID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_SingleSelection_SelectionID]
    ON [dbo].[SingleSelection]([SelectionID] ASC)
    INCLUDE([ActionID]) WITH (FILLFACTOR = 90);


GO

