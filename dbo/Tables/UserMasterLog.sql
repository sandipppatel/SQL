CREATE TABLE [dbo].[UserMasterLog] (
    [UserMasterLogID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]          INT              NOT NULL,
    [ActionBy]        INT              NOT NULL,
    [ActionDate]      DATETIME         NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserMasterLog] PRIMARY KEY CLUSTERED ([UserMasterLogID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_UserMasterLog_UserMaster] FOREIGN KEY ([ActionBy]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_UserMasterLog_UserMaster1] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

