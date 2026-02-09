CREATE TABLE [dbo].[RemoteUserLogin] (
    [RemoteUserLoginID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]            INT              NOT NULL,
    [StartDate]         DATE             CONSTRAINT [DF_RemoteUserLogin_StartDate] DEFAULT ('2016-01-01 00:00:00.000') NOT NULL,
    [EndDate]           DATE             CONSTRAINT [DF_RemoteUserLogin_EndDate] DEFAULT ('2100-12-31 23:59:59.999') NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_RemoteUserLogin_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RemoteUserLogin] PRIMARY KEY CLUSTERED ([RemoteUserLoginID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RemoteUserLogin_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

