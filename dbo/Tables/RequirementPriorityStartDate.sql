CREATE TABLE [dbo].[RequirementPriorityStartDate] (
    [PriorityID]       INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [PriorityDateFrom] DATETIME         NOT NULL,
    [PriorityDateTo]   DATETIME         NULL,
    [Comments]         VARCHAR (MAX)    NULL,
    [RequirementID]    INT              NOT NULL,
    [IsPriority]       BIT              NOT NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_RequirementPriorityStartDate_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [CreatedBy]        INT              NULL,
    [CreatedDate]      DATETIME         CONSTRAINT [DF_RequirementPriority_CreatedDate] DEFAULT (getdate()) NULL,
    [ModifiedBy]       INT              NULL,
    [ModifiedDate]     DATETIME         NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementPriority] PRIMARY KEY CLUSTERED ([PriorityID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementPriorityStartDate_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementPriorityStartDate_RequirementID]
    ON [dbo].[RequirementPriorityStartDate]([RequirementID] DESC)
    INCLUDE([PriorityDateFrom]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementPriorityStartDate_IsPriority]
    ON [dbo].[RequirementPriorityStartDate]([IsPriority] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

