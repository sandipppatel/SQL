CREATE TABLE [dbo].[MultipleSelection] (
    [MultipleSelectionID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ActionTaken]         INT              NOT NULL,
    [ActionTakenDate]     DATETIME         NULL,
    [UserID]              INT              NOT NULL,
    [SelectionID]         INT              NOT NULL,
    [CreationDate]        DATETIME         CONSTRAINT [DF_MultipleSelection_CreattionDate] DEFAULT (getdate()) NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_MultipleSelection_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MultipleSelectionID] PRIMARY KEY CLUSTERED ([MultipleSelectionID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_MultipleSelection_ActionMaster] FOREIGN KEY ([ActionTaken]) REFERENCES [dbo].[ActionMaster] ([ActionID]),
    CONSTRAINT [FK_MultipleSelection_Selection] FOREIGN KEY ([SelectionID]) REFERENCES [dbo].[Selection] ([SelectionID]),
    CONSTRAINT [FK_MultipleSelection_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [UX_Constraint_MultipleSelection_SelectionID_ActionTaken] UNIQUE NONCLUSTERED ([SelectionID] DESC, [ActionTaken] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [Ix_MultipleSelection_ActionTaken_UserID]
    ON [dbo].[MultipleSelection]([ActionTaken] ASC, [UserID] ASC)
    INCLUDE([MultipleSelectionID], [SelectionID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_MultipleSelection_ActionTakenDate]
    ON [dbo].[MultipleSelection]([ActionTakenDate] ASC)
    INCLUDE([SelectionID], [MultipleSelectionID], [UserID], [ActionTaken]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [IX_MultipleSelection_CompanyID_ActionTakenDate]
    ON [dbo].[MultipleSelection]([CompanyID] ASC, [ActionTakenDate] ASC)
    INCLUDE([MultipleSelectionID], [SelectionID], [ActionTaken]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_MultipleSelection_SelectionID_MultipleSelectionID]
    ON [dbo].[MultipleSelection]([MultipleSelectionID] ASC, [SelectionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_MultipleSelection_UserID]
    ON [dbo].[MultipleSelection]([UserID] ASC, [SelectionID] ASC)
    INCLUDE([MultipleSelectionID], [ActionTaken], [ActionTakenDate]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_MultipleSelection_UserID_ActionTaken_ActionTakenDate]
    ON [dbo].[MultipleSelection]([UserID] ASC, [ActionTakenDate] ASC, [ActionTaken] ASC)
    INCLUDE([MultipleSelectionID], [SelectionID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_MultipleSelection__ActionTakenDate_SelectionID]
    ON [dbo].[MultipleSelection]([ActionTakenDate] ASC)
    INCLUDE([SelectionID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_MultipleSelection_ActionTaken_ActionTakenDate]
    ON [dbo].[MultipleSelection]([ActionTaken] ASC, [CompanyID] ASC, [ActionTakenDate] ASC)
    INCLUDE([SelectionID], [MultipleSelectionID], [UserID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_MultipleSelection_ActionTaken_CreationDate]
    ON [dbo].[MultipleSelection]([ActionTaken] ASC, [CreationDate] ASC)
    INCLUDE([SelectionID], [MultipleSelectionID], [UserID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

