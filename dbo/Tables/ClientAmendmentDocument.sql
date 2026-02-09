CREATE TABLE [dbo].[ClientAmendmentDocument] (
    [ClientAmendmentDocumentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientAmendmentID]         INT              NOT NULL,
    [DocumentName]              VARCHAR (300)    NULL,
    [DocumentContent]           VARBINARY (MAX)  NULL,
    [DocumentExtension]         VARCHAR (10)     NULL,
    [DocumentType]              VARCHAR (255)    NULL,
    [CreatedBy]                 INT              NOT NULL,
    [CreatedDate]               DATETIME         CONSTRAINT [DF_ClientAmendmentDocument_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_ClientAmendmentDocument_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__ClientAmendmentDocument] PRIMARY KEY CLUSTERED ([ClientAmendmentDocumentID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__ClientAmendmentDocument_ClientAmendment] FOREIGN KEY ([ClientAmendmentID]) REFERENCES [dbo].[ClientAmendment] ([ClientAmendmentID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

