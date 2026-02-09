CREATE TABLE [dbo].[EmailReceiveFromSvcTextBody] (
    [EmailReceiveFromSvcTxtBodyID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailReceiveFromSvcID]        INT              NOT NULL,
    [EmailReceiveFromTextBody]     VARCHAR (MAX)    NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_EmailReceiveFromSvcTextBody_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcTxtBodyID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__EmailRece__Email__4D1564AE] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

