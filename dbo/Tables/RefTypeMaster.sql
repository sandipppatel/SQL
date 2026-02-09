CREATE TABLE [dbo].[RefTypeMaster] (
    [RefTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RefTypeText] VARCHAR (50)     NOT NULL,
    [CompanyID]   TINYINT          CONSTRAINT [DF_RefTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RefTypeMaster] PRIMARY KEY CLUSTERED ([RefTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

