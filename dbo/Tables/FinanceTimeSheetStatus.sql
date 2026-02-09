CREATE TABLE [dbo].[FinanceTimeSheetStatus] (
    [FinanceTimeSheetStatusID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [StatusText]               VARCHAR (150)    NOT NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_FinanceTimeSheetStatus_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FinanceTimeSheetStatus] PRIMARY KEY CLUSTERED ([FinanceTimeSheetStatusID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

