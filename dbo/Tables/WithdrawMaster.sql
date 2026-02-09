CREATE TABLE [dbo].[WithdrawMaster] (
    [WithdrawID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [WithdrawComment]     VARCHAR (MAX)    NOT NULL,
    [MultipleSelectionID] INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_WithdrawMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [ReasonID]            INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_WithdrawMaster] PRIMARY KEY CLUSTERED ([WithdrawID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_WithdrawMaster_MultipleSelection] FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID]),
    CONSTRAINT [FK_WithdrawMaster_ReasonForStagesMaster] FOREIGN KEY ([ReasonID]) REFERENCES [dbo].[ReasonForStagesMaster] ([ReasonID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_MultipleSelectionID]
    ON [dbo].[WithdrawMaster]([MultipleSelectionID] ASC)
    INCLUDE([WithdrawComment]) WITH (FILLFACTOR = 85);


GO

