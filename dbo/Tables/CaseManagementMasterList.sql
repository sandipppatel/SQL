CREATE TABLE [dbo].[CaseManagementMasterList] (
    [MasterListID]                         INT            IDENTITY (1, 1) NOT NULL,
    [Name]                                 NVARCHAR (100) NOT NULL,
    [Value]                                NVARCHAR (100) NOT NULL,
    [SortOrder]                            SMALLINT       CONSTRAINT [DF_MasterList_SortOrder] DEFAULT ((0)) NOT NULL,
    [CreatedBy]                            INT            NOT NULL,
    [CreatedOn]                            DATETIME       NOT NULL,
    [UpdatedBy]                            INT            NULL,
    [UpdatedOn]                            DATETIME       NULL,
    [IsActive]                             BIT            CONSTRAINT [DF__MasterLis__IsAct__32767D0B] DEFAULT ((0)) NOT NULL,
    [EntryTypeID]                          SMALLINT       NOT NULL,
    [ClientID]                             INT            DEFAULT ((0)) NOT NULL,
    [Code]                                 NVARCHAR (100) NULL,
    [IsDefaultSelected]                    BIT            DEFAULT ((0)) NULL,
    [SubCode]                              NVARCHAR (200) NULL,
    [DisplayName]                          NVARCHAR (500) NULL,
    [CaseManagementTicketCategoryMasterID] INT            NULL,
    [ParentMasterListID]                   INT            NULL,
    [companyID]                            INT            NULL,
    CONSTRAINT [PK_CaseManagementMasterList] PRIMARY KEY CLUSTERED ([MasterListID] ASC) WITH (FILLFACTOR = 95, PAD_INDEX = ON),
    CONSTRAINT [FK_CaseManagementMasterList_CaseManagementMasterList] FOREIGN KEY ([ParentMasterListID]) REFERENCES [dbo].[CaseManagementMasterList] ([MasterListID]),
    CONSTRAINT [FK_CaseManagementMasterList_CaseManagementTicketCategoryMaster] FOREIGN KEY ([CaseManagementTicketCategoryMasterID]) REFERENCES [dbo].[CaseManagementTicketCategoryMaster] ([CaseManagementTicketCategoryMasterID]),
    CONSTRAINT [FK_MasterList_MasterListEntryType] FOREIGN KEY ([EntryTypeID]) REFERENCES [dbo].[CaseManagementMasterListEntryType] ([MasterListEntryTypeID]),
    CONSTRAINT [IX_MasterList] UNIQUE NONCLUSTERED ([Name] ASC, [Value] ASC, [ClientID] ASC, [CaseManagementTicketCategoryMasterID] ASC, [ParentMasterListID] ASC, [companyID] ASC) WITH (FILLFACTOR = 95, PAD_INDEX = ON)
);


GO

