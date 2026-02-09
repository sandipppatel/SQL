CREATE TABLE [dbo].[RCCaseStatusMaster] (
    [CaseStatusID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CaseStatusName] VARCHAR (50)     NOT NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_RangamCaresCaseMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RangamCaresCaseMaster] PRIMARY KEY CLUSTERED ([CaseStatusID] ASC) WITH (FILLFACTOR = 80, PAD_INDEX = ON)
);


GO

