CREATE TABLE [dbo].[CompanyMarketingSignature] (
    [CompanyMarketingSignatureID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CompanyMarketingSignatureText] VARCHAR (MAX)    NOT NULL,
    [CompanyId]                     TINYINT          CONSTRAINT [DF_CompanyMarketingSignature_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CompanyMarketingSignature] PRIMARY KEY CLUSTERED ([CompanyMarketingSignatureID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

