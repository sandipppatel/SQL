CREATE TABLE [dbo].[VeteranServiceMaster] (
    [VeteranServiceMasterID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranServiceText]     VARCHAR (50)     NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranServiceMaster] PRIMARY KEY CLUSTERED ([VeteranServiceMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

