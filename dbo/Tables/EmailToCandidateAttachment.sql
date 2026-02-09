CREATE TABLE [dbo].[EmailToCandidateAttachment] (
    [EmailToCandidateAttachmentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToCandidateID]           INT              NOT NULL,
    [AttachmentName]               VARCHAR (300)    NULL,
    [AttachedDocument]             VARBINARY (MAX)  NULL,
    [DocumentExtension]            VARCHAR (10)     NULL,
    [DocumentType]                 VARCHAR (255)    NULL,
    [CreatedModifiedDate]          DATETIME         NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_EmailToCandidateAttachment_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__EmailToCandidate__1E256B9B] PRIMARY KEY CLUSTERED ([EmailToCandidateAttachmentID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__EmailToCa__Email__2CA8951C] FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[EmailToCandidate] ([EmailToCandidateID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

CREATE NONCLUSTERED INDEX [IX_EmailToCandidateAttachment_EmailToCandidateID]
    ON [dbo].[EmailToCandidateAttachment]([EmailToCandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE FULLTEXT INDEX ON [dbo].[EmailToCandidateAttachment]
    ([AttachmentName] LANGUAGE 1033, [AttachedDocument] TYPE COLUMN [DocumentType] LANGUAGE 1033)
    KEY INDEX [PK__EmailToCandidate__1E256B9B]
    ON [EmailToCandidateAttachment];


GO

