CREATE TABLE [dbo].[IPAddressMaster] (
    [IPAddressMasterID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [StartRange]        VARCHAR (50)     NOT NULL,
    [EndRange]          VARCHAR (50)     NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_IPAddressMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [Country]           NVARCHAR (255)   NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IPAddressMaster] PRIMARY KEY CLUSTERED ([IPAddressMasterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

