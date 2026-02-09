CREATE TABLE [dbo].[GenderMaster] (
    [GenderID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [GenderText] VARCHAR (50)     NOT NULL,
    [CompanyID]  TINYINT          CONSTRAINT [DF_GenderMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_GenderMaster] PRIMARY KEY CLUSTERED ([GenderID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

