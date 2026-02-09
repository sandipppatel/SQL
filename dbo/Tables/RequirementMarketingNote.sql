CREATE TABLE [dbo].[RequirementMarketingNote] (
    [RequirementMarketingNoteID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementMarketingNoteText] NVARCHAR (MAX)   NOT NULL,
    [RequirementID]                INT              NOT NULL,
    [ViewID]                       INT              NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_RequirementMarketingNote_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementMarketingNote] PRIMARY KEY CLUSTERED ([RequirementMarketingNoteID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementMarketingNote_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementMarketingNote_ViewMaster] FOREIGN KEY ([ViewID]) REFERENCES [dbo].[ViewMaster] ([ViewID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementMarketingNote_RequirementID]
    ON [dbo].[RequirementMarketingNote]([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

