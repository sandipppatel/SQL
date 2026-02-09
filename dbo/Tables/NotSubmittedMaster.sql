CREATE TABLE [dbo].[NotSubmittedMaster] (
    [NotSubmittedID]      INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [NotSubmittedComment] VARCHAR (MAX)    NOT NULL,
    [MultipleSelectionID] INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_NotSubmittedMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [ReasonID]            INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_NotSubmittedMaster] PRIMARY KEY CLUSTERED ([NotSubmittedID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_NotSubmittedMaster_MultipleSelection] FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID]),
    CONSTRAINT [FK_NotSubmittedMaster_ReasonForStagesMaster] FOREIGN KEY ([ReasonID]) REFERENCES [dbo].[ReasonForStagesMaster] ([ReasonID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_NotSubmittedMaster_MultipleSelectionID]
    ON [dbo].[NotSubmittedMaster]([MultipleSelectionID] ASC)
    INCLUDE([NotSubmittedID], [NotSubmittedComment]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

