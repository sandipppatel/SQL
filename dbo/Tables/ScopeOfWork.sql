CREATE TABLE [dbo].[ScopeOfWork] (
    [ScopeOfWorkID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID] INT              NOT NULL,
    [Description]   VARCHAR (1000)   NULL,
    [ModifiedDate]  DATETIME         NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ScopeOfWork] PRIMARY KEY CLUSTERED ([ScopeOfWorkID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ScopeOfWork_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

