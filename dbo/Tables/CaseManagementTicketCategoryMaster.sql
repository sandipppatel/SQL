CREATE TABLE [dbo].[CaseManagementTicketCategoryMaster] (
    [CaseManagementTicketCategoryMasterID] INT            IDENTITY (1, 1) NOT NULL,
    [CategoryName]                         NVARCHAR (250) CONSTRAINT [DF_CaseManagementTicketCategoryMaster_SortOrder] DEFAULT ((0)) NOT NULL,
    [CreatedDate]                          DATETIME       NOT NULL,
    [CreatedBy]                            INT            NOT NULL,
    [ClientID]                             INT            NOT NULL,
    CONSTRAINT [PK_CaseManagementTicketCategoryMaster] PRIMARY KEY CLUSTERED ([CaseManagementTicketCategoryMasterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CaseManagementTicketCategoryMaster_CaseManagementClient] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [IX_CaseManagementTicketCategoryMaster] UNIQUE NONCLUSTERED ([CategoryName] ASC, [ClientID] ASC) WITH (FILLFACTOR = 90)
);


GO

