CREATE TABLE [dbo].[RejectedMaster] (
    [RejectedID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RejectedComment]     VARCHAR (MAX)    NOT NULL,
    [RejectedFromAction]  INT              NOT NULL,
    [MultipleSelectionID] INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_RejectedMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [ReasonID]            INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RejectedMaster] PRIMARY KEY CLUSTERED ([RejectedID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RejectedMaster_MultipleSelection] FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID]),
    CONSTRAINT [FK_RejectedMaster_ReasonForStagesMaster] FOREIGN KEY ([ReasonID]) REFERENCES [dbo].[ReasonForStagesMaster] ([ReasonID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_RejectedMaster_MultipleSelectionID]
    ON [dbo].[RejectedMaster]([MultipleSelectionID] ASC)
    INCLUDE([RejectedID], [RejectedComment], [RejectedFromAction]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

