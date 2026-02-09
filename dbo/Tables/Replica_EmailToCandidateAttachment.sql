CREATE TABLE [dbo].[Replica_EmailToCandidateAttachment] (
    [EmailToCandidateAttachmentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToCandidateID]           INT              NOT NULL,
    [AttachmentName]               VARCHAR (300)    NULL,
    [AttachedDocument]             VARBINARY (MAX)  NULL,
    [DocumentExtension]            VARCHAR (10)     NULL,
    [DocumentType]                 VARCHAR (255)    NULL,
    [CreatedModifiedDate]          DATETIME         NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_Replica_EmailToCandidateAttachment_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToCandidateAttachmentID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fk_Replica_EmailToCandidateAttachment_EmailToCandidateID] FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[Replica_EmailToCandidate] ([EmailToCandidateID]) ON DELETE CASCADE
);


GO

