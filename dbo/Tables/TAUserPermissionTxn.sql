CREATE TABLE [dbo].[TAUserPermissionTxn] (
    [UserPermissionTxnID] INT              NOT NULL,
    [UserPermissionID]    INT              NOT NULL,
    [ActionDate]          DATETIME         NULL,
    [ActionBy]            INT              NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL
);


GO

