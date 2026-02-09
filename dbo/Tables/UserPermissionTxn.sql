CREATE TABLE [dbo].[UserPermissionTxn] (
    [UserPermissionTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [UserPermissionID]    INT              NOT NULL,
    [ActionDate]          DATETIME         DEFAULT (getdate()) NULL,
    [ActionBy]            INT              NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserPermissionTxn] PRIMARY KEY CLUSTERED ([UserPermissionTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

