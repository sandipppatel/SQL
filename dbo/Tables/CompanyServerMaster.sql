CREATE TABLE [dbo].[CompanyServerMaster] (
    [CompanyServerID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ServerName]      VARCHAR (255)    NOT NULL,
    [Port]            INT              NOT NULL,
    [IsSMTPOrPOP3]    BIT              NOT NULL,
    [IsSSLRequired]   BIT              NOT NULL,
    [IsActive]        BIT              NOT NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_CompanyServerMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [MailProtocolID]  INT              NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SMTPOrPOP3ServerMaster] PRIMARY KEY CLUSTERED ([CompanyServerID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO


CREATE TRIGGER [dbo].[Trigger_CompanyServerMaster] ON [dbo].[CompanyServerMaster]
INSTEAD OF DELETE
AS
 SET NOCOUNT ON
 RAISERROR ('DELETE to the CompanyServerMaster table is not allowed', 16, 1)

GO

