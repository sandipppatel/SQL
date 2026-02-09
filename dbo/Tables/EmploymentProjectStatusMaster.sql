CREATE TABLE [dbo].[EmploymentProjectStatusMaster] (
    [EmploymentProjectStatusMasterID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentProjectStatusText]     VARCHAR (500)    NOT NULL,
    [CompanyID]                       TINYINT          CONSTRAINT [DF_EmploymentProjectStatusMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentProjectStatusMaster] PRIMARY KEY CLUSTERED ([EmploymentProjectStatusMasterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

