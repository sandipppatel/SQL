CREATE TABLE [dbo].[CaseManagementMasterListEntryType] (
    [MasterListEntryTypeID] SMALLINT      IDENTITY (1, 1) NOT NULL,
    [Name]                  NVARCHAR (30) NOT NULL,
    CONSTRAINT [PK_CaseManagementMasterListEntryType] PRIMARY KEY CLUSTERED ([MasterListEntryTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

