CREATE TABLE [dbo].[IncentiveMaster] (
    [IncentiveID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [IncentiveTitle]       VARCHAR (50)     NOT NULL,
    [IncentiveDescription] VARCHAR (250)    NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_IncentiveMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IncentiveMaster] PRIMARY KEY CLUSTERED ([IncentiveID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

