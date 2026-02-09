CREATE TABLE [dbo].[SendEmailServerMaster] (
    [SendEmailServerID] INT              IDENTITY (1, 1) NOT NULL,
    [ServerName]        VARCHAR (255)    NOT NULL,
    [Port]              INT              NOT NULL,
    [DisplayName]       VARCHAR (255)    NOT NULL,
    [UserName]          VARCHAR (255)    NOT NULL,
    [Password]          VARCHAR (255)    NOT NULL,
    [FromEmail]         VARCHAR (255)    NOT NULL,
    [IsSSLRequired]     BIT              NOT NULL,
    [IsActive]          BIT              NOT NULL,
    [CountryID]         INT              NOT NULL,
    [CompanyID]         INT              NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SendEmailServerMaster] PRIMARY KEY CLUSTERED ([SendEmailServerID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

