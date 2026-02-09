CREATE TABLE [dbo].[EmailReceiveFromSvcTitle] (
    [EmailReceiveFromSvcTitleID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailReceiveFromSvcID]      INT              NOT NULL,
    [EmailReceiveFromSvcTitle]   VARCHAR (1000)   NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_EmailReceiveFromSvcTitle_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcTitleID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__EmailRece__Email__40AF8DC9] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

