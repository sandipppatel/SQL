CREATE TABLE [dbo].[EducationCategoryTxn] (
    [EducationCategoryTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [EducationCategoryID]    INT              NOT NULL,
    [CompanyID]              INT              NULL,
    [Comment]                NVARCHAR (300)   NULL,
    [CreatedBy]              INT              NULL,
    [CreatedDate]            DATETIME         NULL,
    [ModifiedBy]             INT              NULL,
    [ModifiedDate]           DATETIME         NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    [SupportProviderID]      INT              NULL,
    CONSTRAINT [PK_EducationCategoryTxn] PRIMARY KEY CLUSTERED ([EducationCategoryTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EducationCategoryTxn_EducationCategoryMaster] FOREIGN KEY ([EducationCategoryID]) REFERENCES [dbo].[EducationCategoryMaster] ([EducationCategoryID])
);


GO

