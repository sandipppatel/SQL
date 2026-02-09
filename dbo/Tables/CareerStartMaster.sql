CREATE TABLE [dbo].[CareerStartMaster] (
    [CareerStartID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CareerStartText] VARCHAR (25)     NOT NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_CareerStartMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CareerStartMaster] PRIMARY KEY CLUSTERED ([CareerStartID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

