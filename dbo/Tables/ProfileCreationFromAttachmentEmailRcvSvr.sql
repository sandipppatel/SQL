CREATE TABLE [dbo].[ProfileCreationFromAttachmentEmailRcvSvr] (
    [ProfileCreationID]     INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailReceiveFromSvcID] INT              NOT NULL,
    [IsProfileCreated]      BIT              NOT NULL,
    [CandidateID]           INT              NULL,
    [IsExistOrNew]          BIT              NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_ProfileCreationFromAttachmentEmailRcvSvr_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [PortalNameID]          INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ProfileCreationFromAttachmentEmailRcvSvr] PRIMARY KEY CLUSTERED ([ProfileCreationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ProfileCreationFromAttachmentEmailRcvSvr_EmailReceiveFromSvcMaster] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_EmailReceiveFromSvcID_IsExistOrNew]
    ON [dbo].[ProfileCreationFromAttachmentEmailRcvSvr]([EmailReceiveFromSvcID] ASC, [IsExistOrNew] ASC)
    INCLUDE([ProfileCreationID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_ProfileCreationFromAttachmentEmailRcvSvr_IsProfileCreated]
    ON [dbo].[ProfileCreationFromAttachmentEmailRcvSvr]([IsProfileCreated] ASC)
    INCLUDE([ProfileCreationID], [EmailReceiveFromSvcID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

