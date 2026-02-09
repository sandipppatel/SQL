CREATE TABLE [dbo].[EmploymentWorkersCompORLiabilityInsDocument] (
    [DocumentID]           INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentWCorLInsID] INT              NOT NULL,
    [DocumentName]         VARCHAR (300)    NULL,
    [DocumentFile]         VARBINARY (MAX)  NULL,
    [DocumentExtension]    VARCHAR (50)     NULL,
    [DocumentType]         VARCHAR (255)    NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_EmploymentWorkersCompORLiabilityInsDocument_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentWorkersCompORLiabilityInsDocument] PRIMARY KEY CLUSTERED ([DocumentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentWorkersCompORLiabilityInsDocument_EmploymentWorkersCompORLiabilityIns] FOREIGN KEY ([EmploymentWCorLInsID]) REFERENCES [dbo].[EmploymentWorkersCompORLiabilityIns] ([EmploymentWCorLInsID])
);


GO

