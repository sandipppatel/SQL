CREATE TABLE [dbo].[CaseManagementClientEntity] (
    [CompanyEntityID] INT      IDENTITY (1, 1) NOT NULL,
    [ClientID]        INT      NOT NULL,
    [EntityID]        INT      NOT NULL,
    [CreatedBy]       INT      NOT NULL,
    [CreatedOn]       DATETIME NOT NULL,
    [UpdatedBy]       INT      NULL,
    [UpdatedOn]       DATETIME NULL,
    [IsActive]        BIT      DEFAULT ((1)) NOT NULL,
    CONSTRAINT [PK_CaseManagementCompanyEntity] PRIMARY KEY CLUSTERED ([CompanyEntityID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CompanyEntity_MasterList] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[CaseManagementMasterList] ([MasterListID]),
    CONSTRAINT [FK_CompanyEntity_MasterList1] FOREIGN KEY ([EntityID]) REFERENCES [dbo].[CaseManagementMasterList] ([MasterListID]),
    CONSTRAINT [unq_CompanyEntity] UNIQUE NONCLUSTERED ([ClientID] ASC, [EntityID] ASC) WITH (FILLFACTOR = 90)
);


GO

