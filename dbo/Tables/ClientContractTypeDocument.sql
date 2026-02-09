CREATE TABLE [dbo].[ClientContractTypeDocument] (
    [ClientContractTypeDocumentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ContractTypeID]               INT              NOT NULL,
    [ClientID]                     INT              NOT NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_ClientContractTypeDocument_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientDocumentMapping] PRIMARY KEY CLUSTERED ([ClientContractTypeDocumentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientDocumentMapping_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientDocumentMapping_DocumentMaster] FOREIGN KEY ([ContractTypeID]) REFERENCES [dbo].[ContractTypeMaster] ([ContractTypeID])
);


GO

