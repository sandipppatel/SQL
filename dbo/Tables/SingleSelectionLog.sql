CREATE TABLE [dbo].[SingleSelectionLog] (
    [SingleSelectionLogID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SingleSelectionID]    INT              NULL,
    [SelectionID]          INT              NULL,
    [ActionID]             INT              NULL,
    [CompanyID]            TINYINT          NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SingleSelectionLog] PRIMARY KEY CLUSTERED ([SingleSelectionLogID] DESC) WITH (FILLFACTOR = 85)
);


GO

