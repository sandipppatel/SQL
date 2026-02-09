CREATE TABLE [dbo].[ClientDocument] (
    [ClientDocumentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [FileDocument]     VARBINARY (MAX)  NOT NULL,
    [FileType]         VARCHAR (255)    NOT NULL,
    [FileExtension]    VARCHAR (10)     NOT NULL,
    [FileName]         VARCHAR (300)    NOT NULL,
    [DocumentType]     INT              NOT NULL,
    [ContractTypeID]   INT              NOT NULL,
    [Description]      VARCHAR (255)    NULL,
    [ClientID]         INT              NOT NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_ClientDocument_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [CreatedDate]      DATETIME         CONSTRAINT [DF_ClientDocument_CreatedDate] DEFAULT (getdate()) NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientDocument] PRIMARY KEY CLUSTERED ([ClientDocumentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientDocument_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientDocument_ContractTypeMaster] FOREIGN KEY ([ContractTypeID]) REFERENCES [dbo].[ContractTypeMaster] ([ContractTypeID])
);


GO

