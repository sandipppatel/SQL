CREATE TABLE [dbo].[EmailReceiveFromSvcACKFlag] (
    [EmailReceiveFromSvcACKFlagID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailReceiveFromSvcID]        INT              NOT NULL,
    [AcknowledgeFlag]              BIT              NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_EmailReceiveFromSvcACKFlag_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcACKFlagID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__EmailRece__Email__438BFA74] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

CREATE NONCLUSTERED INDEX [Ix_EmailReceiveFromSvcACKFlag_EmailReceiveFromSvcID]
    ON [dbo].[EmailReceiveFromSvcACKFlag]([EmailReceiveFromSvcID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_EmailReceiveFromSvcACKFlag_AcknowledgeFlag]
    ON [dbo].[EmailReceiveFromSvcACKFlag]([AcknowledgeFlag] ASC)
    INCLUDE([EmailReceiveFromSvcID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

