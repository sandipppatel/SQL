CREATE TABLE [dbo].[ClientHiringEmail] (
    [ClientHiringEmailID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]            INT              NOT NULL,
    [HiringEmailText]     VARCHAR (MAX)    NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_ClientHiringEmail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientHiringEmail] PRIMARY KEY CLUSTERED ([ClientHiringEmailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientHiringEmail_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

