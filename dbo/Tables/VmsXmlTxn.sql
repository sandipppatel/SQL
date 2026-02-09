CREATE TABLE [dbo].[VmsXmlTxn] (
    [VmsXmlTxnID]            INT              IDENTITY (1, 1) NOT NULL,
    [XmlData]                VARCHAR (MAX)    NULL,
    [CreatedDate]            DATETIME         NULL,
    [IsImport]               BIT              CONSTRAINT [DF_VmsXmlTxn_IsImport] DEFAULT ((0)) NOT NULL,
    [CompanyID]              INT              NULL,
    [JAI]                    DECIMAL (9, 2)   NULL,
    [LAI]                    DECIMAL (9, 2)   NULL,
    [ScoreUrl]               VARCHAR (255)    NULL,
    [CityName]               VARCHAR (50)     NULL,
    [Zipcode]                VARCHAR (20)     NULL,
    [JobDescription]         VARCHAR (MAX)    NULL,
    [JobTitle]               VARCHAR (100)    NULL,
    [RequirementID]          INT              NULL,
    [ClientID]               INT              NULL,
    [ETag]                   VARCHAR (50)     NULL,
    [FileName]               VARCHAR (150)    NULL,
    [NumberOfActualJobInXml] INT              NULL,
    [NumberOfImportJob]      INT              NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VmsXmlTxn] PRIMARY KEY CLUSTERED ([VmsXmlTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VmsXmlTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_ETag]
    ON [dbo].[VmsXmlTxn]([ETag] ASC) WITH (FILLFACTOR = 90);


GO

