CREATE TABLE [dbo].[PayRateTypeMaster] (
    [PayRateTypeID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [PayRateTypeText]        VARCHAR (100)    NOT NULL,
    [CompanyID]              TINYINT          CONSTRAINT [DF_PayRateTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    [DisplayPayRateTypeText] VARCHAR (100)    NULL,
    CONSTRAINT [PK_PayRateTypeMaster] PRIMARY KEY CLUSTERED ([PayRateTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

