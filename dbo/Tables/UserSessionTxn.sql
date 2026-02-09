CREATE TABLE [dbo].[UserSessionTxn] (
    [UserSessionID]       INT              IDENTITY (1, 1) NOT NULL,
    [UserID]              INT              NOT NULL,
    [SessionID]           VARCHAR (200)    NOT NULL,
    [LoginTime]           DATETIME         NULL,
    [LogoutTime]          DATETIME         NULL,
    [LogoutBySessionID]   VARCHAR (200)    NULL,
    [LoginBrowserDetail]  VARCHAR (500)    NULL,
    [LogoutBrowserDetail] VARCHAR (500)    NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserSessionTxn] PRIMARY KEY CLUSTERED ([UserSessionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserSessionTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

