CREATE TABLE [dbo].[HiringStatusMaster] (
    [HiringStatusID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [HiringStatusText] VARCHAR (100)    NOT NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_HiringStatusMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_HiringStatusMaster] PRIMARY KEY CLUSTERED ([HiringStatusID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

