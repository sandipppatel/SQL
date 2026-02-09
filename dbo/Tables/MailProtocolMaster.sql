CREATE TABLE [dbo].[MailProtocolMaster] (
    [MailProtocolID] INT              IDENTITY (1, 1) NOT NULL,
    [ProtocolName]   VARCHAR (50)     NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MailProtocolMaster] PRIMARY KEY CLUSTERED ([MailProtocolID] ASC) WITH (FILLFACTOR = 90)
);


GO

