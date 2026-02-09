CREATE TABLE [dbo].[MSPMaster] (
    [MSPMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [MSPName]     VARCHAR (50)     NULL,
    [CompanyID]   TINYINT          CONSTRAINT [DF_MSPMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MSPMaster] PRIMARY KEY CLUSTERED ([MSPMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

