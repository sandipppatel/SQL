CREATE TABLE [dbo].[SupportProviderEducationCategoryTxn] (
    [EducationCategoryTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [EducationCategoryID]    INT              NOT NULL,
    [SupportProviderID]      INT              NULL,
    [Comment]                NVARCHAR (300)   NULL,
    [CreatedBy]              INT              NULL,
    [CreatedDate]            DATETIME         NULL,
    [ModifiedBy]             INT              NULL,
    [ModifiedDate]           DATETIME         NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderEducationCategoryTxn] PRIMARY KEY CLUSTERED ([EducationCategoryTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderEducationCategoryTxn_EducationCategoryMaster] FOREIGN KEY ([EducationCategoryID]) REFERENCES [dbo].[EducationCategoryMaster] ([EducationCategoryID]),
    CONSTRAINT [FK_SupportProviderEducationCategoryTxn_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

