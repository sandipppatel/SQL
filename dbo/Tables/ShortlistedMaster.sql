CREATE TABLE [dbo].[ShortlistedMaster] (
    [ShortlistedID]            INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ShortlistedStatusComment] VARCHAR (MAX)    NULL,
    [MultipleSelectionID]      INT              NOT NULL,
    [ShortlistedStatus]        TINYINT          CONSTRAINT [DF_ShortlistedMaster_ShortlistedStatus] DEFAULT ((0)) NOT NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_ShortlistedMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ShortlistedMaster] PRIMARY KEY CLUSTERED ([ShortlistedID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ShortlistedMaster_MultipleSelection] FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_ShortlistedMaster_MultipleSelectionID]
    ON [dbo].[ShortlistedMaster]([MultipleSelectionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

