CREATE TABLE [dbo].[GrossProfitMarginIncentiveTypeMaster] (
    [GPMIncentiveTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [GPMIncentiveTypeText] VARCHAR (20)     NOT NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_GrossProfitMarginIncentiveTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_GrossProfitMarginIncentiveTypeMaster] PRIMARY KEY CLUSTERED ([GPMIncentiveTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

