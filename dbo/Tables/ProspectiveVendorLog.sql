CREATE TABLE [dbo].[ProspectiveVendorLog] (
    [ProspectiveVendorLogID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ProspectiveVendorID]    INT              NULL,
    [ProspectiveID]          INT              NULL,
    [VendorID]               INT              NULL,
    [CompanyID]              TINYINT          NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ProspectiveVendorLog] PRIMARY KEY CLUSTERED ([ProspectiveVendorLogID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

