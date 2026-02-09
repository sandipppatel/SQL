CREATE TABLE [dbo].[JobHistoryOverview] (
    [JobHistoryOverviewID] INT              IDENTITY (1, 1) NOT NULL,
    [MultipleSelectionID]  INT              NOT NULL,
    [CurrentStage]         VARCHAR (250)    NOT NULL,
    [UserID]               INT              NOT NULL,
    [CreatedDate]          DATETIME         NOT NULL,
    [Comment]              VARCHAR (MAX)    NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobHistoryOverview] PRIMARY KEY CLUSTERED ([JobHistoryOverviewID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_JobHistoryOverview_MultipleSelection] FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID]),
    CONSTRAINT [FK_JobHistoryOverview_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

