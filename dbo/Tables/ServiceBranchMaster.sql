CREATE TABLE [dbo].[ServiceBranchMaster] (
    [ServiceBranchID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ServiceBranchText] VARCHAR (150)    NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_ServiceBranchMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ServiceBranchMaster] PRIMARY KEY CLUSTERED ([ServiceBranchID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

