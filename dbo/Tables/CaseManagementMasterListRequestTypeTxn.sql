CREATE TABLE [dbo].[CaseManagementMasterListRequestTypeTxn] (
    [MasterListID]  INT NOT NULL,
    [RequestTypeID] INT NOT NULL,
    [CompanyID]     INT NULL,
    CONSTRAINT [FK_CaseManagementMasterListRequestTypeTxn_CaseManagementMasterList] FOREIGN KEY ([MasterListID]) REFERENCES [dbo].[CaseManagementMasterList] ([MasterListID]),
    CONSTRAINT [FK_CaseManagementMasterListRequestTypeTxn_CaseManagementRequestType] FOREIGN KEY ([RequestTypeID]) REFERENCES [dbo].[CaseManagementRequestType] ([RequestTypeID])
);


GO

