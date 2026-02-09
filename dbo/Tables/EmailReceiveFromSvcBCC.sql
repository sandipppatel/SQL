CREATE TABLE [dbo].[EmailReceiveFromSvcBCC] (
    [EmailReceiveFromSvcBCCID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailReceiveFromSvcID]    INT              NOT NULL,
    [BCCTo]                    VARCHAR (MAX)    NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_EmailReceiveFromSvcBCC_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcBCCID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__EmailRece__Email__3DD3211E] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

CREATE NONCLUSTERED INDEX [Ix_EmailReceiveFromSvcID]
    ON [dbo].[EmailReceiveFromSvcBCC]([EmailReceiveFromSvcID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

