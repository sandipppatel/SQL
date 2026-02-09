CREATE TABLE [dbo].[EmailReceiveFromSvcProcessFlag] (
    [EmailReceiveFromSvcProcessFlagID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailReceiveFromSvcID]            INT              NOT NULL,
    [ProcessFlag]                      BIT              NULL,
    [CompanyID]                        TINYINT          CONSTRAINT [DF_EmailReceiveFromSvcProcessFlag_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcProcessFlagID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__EmailRece__Email__4668671F] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

