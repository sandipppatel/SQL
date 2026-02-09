CREATE TABLE [dbo].[RequirementSearchString] (
    [RequirementSearchStringID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SearchString]              VARCHAR (1000)   NOT NULL,
    [RequirementID]             INT              NOT NULL,
    [UserID]                    INT              NOT NULL,
    [CreatedDate]               DATETIME         DEFAULT (getdate()) NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_RequirementSearchString_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsKeywordChecked]          BIT              NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementSearchString] PRIMARY KEY CLUSTERED ([RequirementSearchStringID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementSearchString_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementSearchString_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementSearchString_CompanyID]
    ON [dbo].[RequirementSearchString]([CompanyID] ASC)
    INCLUDE([RequirementSearchStringID], [RequirementID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_UserID]
    ON [dbo].[RequirementSearchString]([UserID] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementSearchString_RequirementID]
    ON [dbo].[RequirementSearchString]([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE FULLTEXT INDEX ON [dbo].[RequirementSearchString]
    ([SearchString] LANGUAGE 1033)
    KEY INDEX [PK_RequirementSearchString]
    ON [RequirementSearchStringCatalog];


GO

