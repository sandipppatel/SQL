CREATE TABLE [dbo].[CustomerComplainStatusMaster] (
    [CustomerComplainStatusID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CustomerComplainStatusText] VARCHAR (20)     NOT NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_CustomerComplainStatusMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CustomerComplainStatus] PRIMARY KEY CLUSTERED ([CustomerComplainStatusID] ASC) WITH (FILLFACTOR = 90)
);


GO

