CREATE TABLE [dbo].[RequirementUserLog] (
    [RequirementUserHistoryID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]            INT              NOT NULL,
    [UserID]                   INT              NOT NULL,
    [LogDate]                  DATETIME         DEFAULT (getdate()) NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([RequirementUserHistoryID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementMaster_RequirementUserHistory] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

