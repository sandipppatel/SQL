CREATE TABLE [dbo].[ProfileCreationFromEmailRcvSvr] (
    [ProfileCreationID]     INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailReceiveFromSvcID] INT              NOT NULL,
    [IsProfileCreated]      BIT              NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_ProfileCreationFromEmailRcvSvr_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsRchilli]             BIT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ProfileCreationFromEmailRcvSvr] PRIMARY KEY CLUSTERED ([ProfileCreationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ProfileCreationFromEmailRcvSvr_EmailReceiveFromSvcMaster] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID])
);


GO

CREATE NONCLUSTERED INDEX [IX_ProfileCreationFromEmailRcvSvr_IsProfileCreated_IsRchilli]
    ON [dbo].[ProfileCreationFromEmailRcvSvr]([IsProfileCreated] ASC, [IsRchilli] ASC)
    INCLUDE([ProfileCreationID], [EmailReceiveFromSvcID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

