CREATE TABLE [dbo].[IntensityDetailSelection] (
    [IntensityDetailID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SelectionID]       INT              NOT NULL,
    [IntensityMasterID] INT              NULL,
    [UserID]            INT              NOT NULL,
    [ResumeStatus]      INT              CONSTRAINT [DF__Intensity__Resum__4E952F7A] DEFAULT ((0)) NOT NULL,
    [IntensityComment]  VARCHAR (500)    NULL,
    [CommentDate]       DATETIME         CONSTRAINT [DF__Intensity__Comme__4F8953B3] DEFAULT (getdate()) NULL,
    [CommentBy]         INT              NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_IntensityDetailSelection_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IntensityDetailSelection] PRIMARY KEY CLUSTERED ([IntensityDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_IntensityDetailSelection_IntensityMaster] FOREIGN KEY ([IntensityMasterID]) REFERENCES [dbo].[IntensityMaster] ([IntensityMasterID]),
    CONSTRAINT [FK_IntensityDetailSelection_Selection] FOREIGN KEY ([SelectionID]) REFERENCES [dbo].[Selection] ([SelectionID]),
    CONSTRAINT [FK_IntensityDetailSelection_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_IntensityDetailSelection_UserMaster_CommentBy] FOREIGN KEY ([CommentBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_IntensityDetailSelection_SelectionID]
    ON [dbo].[IntensityDetailSelection]([SelectionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_IntensityDetailSelection_UserID_CommentDate]
    ON [dbo].[IntensityDetailSelection]([UserID] ASC, [CommentDate] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

