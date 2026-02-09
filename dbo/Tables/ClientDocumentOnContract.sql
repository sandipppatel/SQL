CREATE TABLE [dbo].[ClientDocumentOnContract] (
    [ClientDocumentOnContractID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientContractTypeDocumentID] INT              NOT NULL,
    [DocumentID]                   INT              NOT NULL,
    [IsOptional]                   BIT              NOT NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_ClientDocumentOnContract_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsClearance]                  BIT              CONSTRAINT [IsClearance] DEFAULT ((0)) NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientDocumentMappingContract] PRIMARY KEY CLUSTERED ([ClientDocumentOnContractID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientDocumentOnContract_ClientContractDocument] FOREIGN KEY ([ClientContractTypeDocumentID]) REFERENCES [dbo].[ClientContractTypeDocument] ([ClientContractTypeDocumentID]),
    CONSTRAINT [FK_ClientDocumentOnContract_DocumentMaster] FOREIGN KEY ([DocumentID]) REFERENCES [dbo].[DocumentMaster] ([DocumentID])
);


GO

