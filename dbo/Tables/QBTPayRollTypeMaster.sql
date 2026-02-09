CREATE TABLE [dbo].[QBTPayRollTypeMaster] (
    [QBTPayRollTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [QBTPayRollTypeText] VARCHAR (150)    NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_QBTPayRollTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_QBTPayRollTypeMaster] PRIMARY KEY CLUSTERED ([QBTPayRollTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

