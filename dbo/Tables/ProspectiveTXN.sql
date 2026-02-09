CREATE TABLE [dbo].[ProspectiveTXN] (
    [ProspectiveTXNID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [MultipleSelectionID] INT              NOT NULL,
    [ProspectiveID]       INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_ProspectiveTXN_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ProspectiveTXN] PRIMARY KEY CLUSTERED ([ProspectiveTXNID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ProspectiveTXN_MultipleSelection] FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID]),
    CONSTRAINT [FK_ProspectiveTXN_ProspectiveMaster] FOREIGN KEY ([ProspectiveID]) REFERENCES [dbo].[ProspectiveMaster] ([ProspectiveID])
);


GO

CREATE NONCLUSTERED INDEX [IX_ProspectiveTXN_MultipleSelectionID]
    ON [dbo].[ProspectiveTXN]([MultipleSelectionID] ASC)
    INCLUDE([ProspectiveID], [ProspectiveTXNID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_ProspectiveTXN_ProspectiveID]
    ON [dbo].[ProspectiveTXN]([ProspectiveID] ASC)
    INCLUDE([MultipleSelectionID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

