CREATE TABLE [dbo].[FlagMaster] (
    [FlagID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [FlagName]  VARCHAR (50)     NOT NULL,
    [CompanyID] TINYINT          CONSTRAINT [DF_FlagMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FlagMaster] PRIMARY KEY CLUSTERED ([FlagID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

