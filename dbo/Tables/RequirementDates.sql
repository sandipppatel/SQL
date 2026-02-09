CREATE TABLE [dbo].[RequirementDates] (
    [RequirementDatesID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]      INT              NOT NULL,
    [CreatedDate]        DATETIME         NULL,
    [ModifiedDate]       DATETIME         NULL,
    [ReOpenDate]         DATETIME         NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_RequirementDates_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementDates] PRIMARY KEY CLUSTERED ([RequirementDatesID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementDates_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementDates_ModifiedDate]
    ON [dbo].[RequirementDates]([ModifiedDate] DESC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementDates_CreatedDate]
    ON [dbo].[RequirementDates]([CreatedDate] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementDates_RequirementID]
    ON [dbo].[RequirementDates]([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

