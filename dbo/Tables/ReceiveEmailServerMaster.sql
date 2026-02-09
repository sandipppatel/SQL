CREATE TABLE [dbo].[ReceiveEmailServerMaster] (
    [ReceiveEmailServerID] INT              IDENTITY (1, 1) NOT NULL,
    [ServerName]           VARCHAR (255)    NOT NULL,
    [Port]                 INT              NOT NULL,
    [UserName]             VARCHAR (255)    NOT NULL,
    [Password]             VARCHAR (255)    NOT NULL,
    [Email]                VARCHAR (255)    NOT NULL,
    [IsSSLRequired]        BIT              NOT NULL,
    [IsActive]             BIT              NOT NULL,
    [CountryID]            INT              NOT NULL,
    [CompanyID]            INT              NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReceiveEmailServerMaster] PRIMARY KEY CLUSTERED ([ReceiveEmailServerID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

