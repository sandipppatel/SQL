CREATE TABLE [dbo].[EmploymentProjectStatusDetail] (
    [ProjectStatusDtlID]              INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentProjectStatusMasterID] INT              NOT NULL,
    [EmploymentOATXNID]               INT              NOT NULL,
    [ProjectStatusComment]            VARCHAR (1000)   NULL,
    [ProjectStatusDate]               DATETIME         NULL,
    [CompanyID]                       TINYINT          CONSTRAINT [DF_EmploymentProjectStatusDetail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    [AnticipatedDate]                 DATETIME         NULL,
    [SelectedForConversionDate]       DATETIME         NULL,
    CONSTRAINT [PK_EmploymentProjectStatusDetail] PRIMARY KEY CLUSTERED ([ProjectStatusDtlID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentProjectStatusDetail_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID]),
    CONSTRAINT [FK_EmploymentProjectStatusDetail_EmploymentProjectStatusMaster] FOREIGN KEY ([EmploymentProjectStatusMasterID]) REFERENCES [dbo].[EmploymentProjectStatusMaster] ([EmploymentProjectStatusMasterID])
);


GO

CREATE NONCLUSTERED INDEX [IX_EmploymentOATXNID_EmploymentProjectStatusMasterID]
    ON [dbo].[EmploymentProjectStatusDetail]([EmploymentOATXNID] ASC, [EmploymentProjectStatusMasterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

