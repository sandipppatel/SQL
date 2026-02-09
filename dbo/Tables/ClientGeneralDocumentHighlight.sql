CREATE TABLE [dbo].[ClientGeneralDocumentHighlight] (
    [ClientGeneralDocumentHighlightID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientGeneralDocumentID]          INT              NOT NULL,
    [Highlight]                        VARCHAR (255)    NULL,
    [CreatedBy]                        INT              NULL,
    [CreatedDate]                      DATETIME         CONSTRAINT [DF_ClientGeneralDocumentHighlight_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                       INT              NULL,
    [ModifiedDate]                     DATETIME         NULL,
    [CompanyID]                        TINYINT          CONSTRAINT [DF_ClientGeneralDocumentHighlight_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientGeneralDocumentHighlight] PRIMARY KEY CLUSTERED ([ClientGeneralDocumentHighlightID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientGeneralDocumentHighlight_ClientGeneralDocument] FOREIGN KEY ([ClientGeneralDocumentID]) REFERENCES [dbo].[ClientGeneralDocument] ([ClientGeneralDocumentID])
);


GO

