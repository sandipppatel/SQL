CREATE TABLE [dbo].[CaseManagementEntityDatabaseSetup] (
    [EntityDatabaseSetupID]     INT            IDENTITY (1, 1) NOT NULL,
    [EntityID]                  INT            NOT NULL,
    [DatabaseName]              NVARCHAR (50)  NOT NULL,
    [TableName]                 NVARCHAR (50)  NOT NULL,
    [Label]                     NVARCHAR (50)  NOT NULL,
    [ValueField]                NVARCHAR (50)  NOT NULL,
    [TextField]                 NVARCHAR (100) NOT NULL,
    [CaseTypeRole_DatabaseName] NVARCHAR (50)  NULL,
    [CaseTypeRole_TableName]    NVARCHAR (50)  NULL,
    [CaseTypeRole_ValueField]   NVARCHAR (50)  NULL,
    [CaseTypeRole_TextField]    NVARCHAR (100) NULL,
    [AssignedTo_DatabaseName]   NVARCHAR (50)  NULL,
    [AssignedTo_TableName]      NVARCHAR (50)  NULL,
    [AssignedTo_ValueField]     NVARCHAR (50)  NULL,
    [AssignedTo_TextField]      NVARCHAR (100) NULL,
    CONSTRAINT [PK_CaseManagementEntityDatabaseSetup] PRIMARY KEY CLUSTERED ([EntityDatabaseSetupID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EntityDatabaseSetup_MasterList] FOREIGN KEY ([EntityID]) REFERENCES [dbo].[CaseManagementMasterList] ([MasterListID]),
    CONSTRAINT [IX_EntityDatabaseSetup] UNIQUE NONCLUSTERED ([EntityID] ASC) WITH (FILLFACTOR = 90)
);


GO

