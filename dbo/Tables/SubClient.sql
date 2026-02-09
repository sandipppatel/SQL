CREATE TABLE [dbo].[SubClient] (
    [SubClientID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SubClientDescription] VARCHAR (500)    NOT NULL,
    [ClientID]             INT              NOT NULL,
    [SubClientCode]        VARCHAR (50)     NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_SubClient_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubClient] PRIMARY KEY CLUSTERED ([SubClientID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fp_SubClient_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

