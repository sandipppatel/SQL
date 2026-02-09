CREATE TABLE [dbo].[ProspectiveTXNLog] (
    [ProspectiveTXNLogID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ProspectiveTXNID]    INT              NULL,
    [MultipleSelectionID] INT              NULL,
    [ProspectiveID]       INT              NULL,
    [CompanyID]           TINYINT          NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ProspectiveTXNLog] PRIMARY KEY CLUSTERED ([ProspectiveTXNLogID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

