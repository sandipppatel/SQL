CREATE TABLE [dbo].[CaseManagementMasterListEmailTemplateTxn] (
    [MasterListEmailTemplateTxnID] INT IDENTITY (1, 1) NOT NULL,
    [StatusMasterListID]           INT NOT NULL,
    [TenantTemplateTxnID]          INT NOT NULL,
    [CategoryID]                   INT NULL,
    [EntityID]                     INT NULL,
    [RequestTypeID]                INT NULL,
    [IsInternalUser]               BIT NULL,
    [StagesID]                     INT NULL,
    [CompanyID]                    INT NULL,
    PRIMARY KEY CLUSTERED ([MasterListEmailTemplateTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CaseManagementMasterListEmailTemplateTxn_StatusMasterListID] FOREIGN KEY ([StatusMasterListID]) REFERENCES [dbo].[CaseManagementMasterList] ([MasterListID]),
    CONSTRAINT [FK_CaseManagementMasterListEmailTemplateTxn_TenantTemplateTxnID] FOREIGN KEY ([TenantTemplateTxnID]) REFERENCES [dbo].[TenantTemplateTxn] ([TenantTemplateTxnId])
);


GO

