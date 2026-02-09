CREATE TABLE [dbo].[EmailStatusMaster] (
    [EmailStatusID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailStatusText] VARCHAR (25)     NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_EmailStatusMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailStatusID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

