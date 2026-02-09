CREATE TABLE [dbo].[TenantSectionMaster] (
    [TenantSectionMasterId] INT              IDENTITY (1, 1) NOT NULL,
    [SectionName]           NVARCHAR (128)   NOT NULL,
    [SectionContent]        NVARCHAR (MAX)   NOT NULL,
    [SortIndex]             TINYINT          NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantSectionMaster] PRIMARY KEY CLUSTERED ([TenantSectionMasterId] ASC) WITH (FILLFACTOR = 90)
);


GO

