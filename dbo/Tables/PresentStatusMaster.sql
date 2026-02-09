CREATE TABLE [dbo].[PresentStatusMaster] (
    [PresentStatusID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [PresentStatusText] VARCHAR (50)     NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_PresentStatusMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PresentStatusMaster] PRIMARY KEY CLUSTERED ([PresentStatusID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

