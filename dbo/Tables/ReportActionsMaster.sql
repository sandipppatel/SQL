CREATE TABLE [dbo].[ReportActionsMaster] (
    [ReportActionsID] INT              IDENTITY (1, 1) NOT NULL,
    [ReportText]      VARCHAR (250)    NOT NULL,
    [CreatedDate]     DATETIME         DEFAULT (getdate()) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReportActionsMaster] PRIMARY KEY CLUSTERED ([ReportActionsID] ASC) WITH (FILLFACTOR = 90)
);


GO

