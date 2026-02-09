CREATE TABLE [dbo].[ClientScoreCard] (
    [ClientScoreCardID]   INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]            INT              NOT NULL,
    [Description]         VARCHAR (MAX)    NOT NULL,
    [SCDocumentName]      VARCHAR (300)    NULL,
    [SCDocument]          VARBINARY (MAX)  NULL,
    [SCDocumentLabel]     VARCHAR (255)    NULL,
    [SCDocumentExtension] VARCHAR (10)     NULL,
    [SCDocumentType]      VARCHAR (255)    NULL,
    [CreatedBy]           INT              NULL,
    [CreatedDate]         DATETIME         NOT NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_ClientScoreCard_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientScoreCard] PRIMARY KEY CLUSTERED ([ClientScoreCardID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientScoreCard_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

