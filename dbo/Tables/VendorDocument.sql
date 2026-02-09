CREATE TABLE [dbo].[VendorDocument] (
    [VendorDocumentID] INT              IDENTITY (1, 1) NOT NULL,
    [VendorID]         INT              NOT NULL,
    [FileDocument]     VARBINARY (MAX)  NOT NULL,
    [FileType]         VARCHAR (255)    NOT NULL,
    [FileExtension]    VARCHAR (10)     NOT NULL,
    [FileName]         VARCHAR (300)    NOT NULL,
    [DocumentStatus]   INT              NOT NULL,
    [IsArchieve]       TINYINT          NOT NULL,
    [CreatedDate]      DATETIME         CONSTRAINT [DF_VendorDocument_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]        INT              NOT NULL,
    [ModifiedDate]     DATETIME         NULL,
    [ModifiedBy]       INT              NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_VendorDocument_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VendorDocument] PRIMARY KEY CLUSTERED ([VendorDocumentID] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_VendorDocument_VendorMaster] FOREIGN KEY ([VendorID]) REFERENCES [dbo].[VendorMaster] ([VendorID])
);


GO

