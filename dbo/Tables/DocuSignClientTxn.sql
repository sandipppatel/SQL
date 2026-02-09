CREATE TABLE [dbo].[DocuSignClientTxn] (
    [DocuSignId]         INT              IDENTITY (1, 1) NOT NULL,
    [ClientUserID]       INT              NOT NULL,
    [Name]               VARCHAR (50)     NULL,
    [Email]              VARCHAR (255)    NOT NULL,
    [RecipientSigingUrl] VARCHAR (255)    NULL,
    [CreatedDate]        DATETIME         DEFAULT (getdate()) NOT NULL,
    [EnvelopeId]         VARCHAR (255)    NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_DocuSignClientTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [RequirementID]      INT              NULL,
    [IsActive]           BIT              DEFAULT ((1)) NULL,
    [IsSent]             BIT              DEFAULT ((0)) NULL,
    [ExpiryDate]         DATETIME         NULL,
    [EnvelopeSubject]    VARCHAR (150)    NULL,
    [IsDocumentDownload] BIT              CONSTRAINT [DF_DocuSignClientTxn_IsDocumentDowload] DEFAULT ((0)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DocuSignClientTxn] PRIMARY KEY CLUSTERED ([DocuSignId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

