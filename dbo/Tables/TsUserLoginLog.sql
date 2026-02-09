CREATE TABLE [dbo].[TsUserLoginLog] (
    [TsUserLoginLogID] INT              IDENTITY (1, 1) NOT NULL,
    [Email]            NVARCHAR (255)   NOT NULL,
    [LoginTime]        DATETIME         NOT NULL,
    [BrowserDetail]    NVARCHAR (500)   NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL
);


GO

