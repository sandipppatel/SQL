CREATE TABLE [dbo].[ClientHiringDocument] (
    [ClientHiringDocumentID]     INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]                   INT              NOT NULL,
    [ContractTypeID]             INT              NOT NULL,
    [IsDocumentVerified]         BIT              NOT NULL,
    [HiringDocumentName]         VARCHAR (300)    NULL,
    [HiringDocument]             VARBINARY (MAX)  NULL,
    [HiringDocumentLabel]        VARCHAR (255)    NULL,
    [DocumentExtension]          VARCHAR (10)     NULL,
    [DocumentType]               VARCHAR (255)    NULL,
    [ClientDocumentOnContractID] INT              NULL,
    [EmploymentOATXNID]          INT              NOT NULL,
    [CreatedBy]                  INT              NULL,
    [ModifiedBy]                 INT              NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_ClientHiringDocument_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsAuditComplete]            BIT              NULL,
    [IsFromCandidate]            BIT              DEFAULT ((0)) NOT NULL,
    [InternalAuditCompleteDate]  DATETIME         NULL,
    [FinalAuditCompleteDate]     DATETIME         NULL,
    [InternalAuditBy]            INT              NULL,
    [FinalAuditBy]               INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientHiringDocument] PRIMARY KEY CLUSTERED ([ClientHiringDocumentID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientHiringDocument_ClientDocumentOnContract] FOREIGN KEY ([ClientDocumentOnContractID]) REFERENCES [dbo].[ClientDocumentOnContract] ([ClientDocumentOnContractID]),
    CONSTRAINT [FK_ClientHiringDocument_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientHiringDocument_ContractTypeMaster] FOREIGN KEY ([ContractTypeID]) REFERENCES [dbo].[ContractTypeMaster] ([ContractTypeID]),
    CONSTRAINT [FK_ClientHiringDocument_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_ClientHiringDocument_EmploymentID]
    ON [dbo].[ClientHiringDocument]([EmploymentOATXNID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

