CREATE TABLE [dbo].[TravelMaster] (
    [TravelID]            INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [WillingToTravelText] VARCHAR (200)    NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_TravelMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TravelMaster] PRIMARY KEY CLUSTERED ([TravelID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

