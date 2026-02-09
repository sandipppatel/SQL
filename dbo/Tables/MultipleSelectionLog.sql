CREATE TABLE [dbo].[MultipleSelectionLog] (
    [MultipleSelectionIDLog] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [MultipleSelectionID]    INT              NULL,
    [ActionTaken]            INT              NULL,
    [ActionTakenDate]        DATETIME         NULL,
    [UserID]                 INT              NULL,
    [SelectionID]            INT              NULL,
    [CreationDate]           DATETIME         NULL,
    [CompanyID]              TINYINT          NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL
);


GO

