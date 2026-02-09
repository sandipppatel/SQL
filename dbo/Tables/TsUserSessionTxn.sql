CREATE TABLE [dbo].[TsUserSessionTxn] (
    [TsUserSessionID]     INT              IDENTITY (1, 1) NOT NULL,
    [Email]               NVARCHAR (255)   NOT NULL,
    [SessionID]           NVARCHAR (200)   NOT NULL,
    [LoginTime]           DATETIME         NULL,
    [LogoutTime]          DATETIME         NULL,
    [LogoutBySessionID]   NVARCHAR (200)   NULL,
    [LoginBrowserDetail]  NVARCHAR (500)   NULL,
    [LogoutBrowserDetail] NVARCHAR (500)   NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TsUserSessionTxn] PRIMARY KEY CLUSTERED ([TsUserSessionID] ASC) WITH (FILLFACTOR = 90)
);


GO

