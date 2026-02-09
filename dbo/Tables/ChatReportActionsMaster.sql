CREATE TABLE [dbo].[ChatReportActionsMaster] (
    [ChatReportActionsID] INT              IDENTITY (1, 1) NOT NULL,
    [ChatReportText]      VARCHAR (250)    NOT NULL,
    [CreatedDate]         DATETIME         DEFAULT (getdate()) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ChatReportActionsMaster] PRIMARY KEY CLUSTERED ([ChatReportActionsID] ASC) WITH (FILLFACTOR = 90)
);


GO

