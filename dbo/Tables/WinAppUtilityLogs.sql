CREATE TABLE [dbo].[WinAppUtilityLogs] (
    [WinAppLogID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]    INT              NULL,
    [Type]        VARCHAR (200)    NULL,
    [Message]     VARCHAR (2000)   NULL,
    [Description] VARCHAR (2000)   NULL,
    [CreatedBy]   INT              NULL,
    [CreatedDate] DATETIME         DEFAULT (getdate()) NULL,
    [Status1]     BIT              NULL,
    [Status2]     BIT              NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_WinAppUtilityLogs] PRIMARY KEY CLUSTERED ([WinAppLogID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

