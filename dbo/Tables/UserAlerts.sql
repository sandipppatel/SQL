CREATE TABLE [dbo].[UserAlerts] (
    [UserAlertID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]      INT              NOT NULL,
    [StateID]     INT              NOT NULL,
    [CompanyID]   TINYINT          CONSTRAINT [DF_UserAlerts_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserAlerts] PRIMARY KEY CLUSTERED ([UserAlertID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_UserAlerts_StateMaster] FOREIGN KEY ([StateID]) REFERENCES [dbo].[StateMaster] ([StateID]),
    CONSTRAINT [FK_UserAlerts_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

