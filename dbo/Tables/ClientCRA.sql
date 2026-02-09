CREATE TABLE [dbo].[ClientCRA] (
    [ClientCRAID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]       INT              NOT NULL,
    [ClientCRAEmail] VARCHAR (255)    NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_ClientCRA_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientCRA] PRIMARY KEY CLUSTERED ([ClientCRAID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientCRA_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

