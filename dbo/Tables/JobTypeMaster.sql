CREATE TABLE [dbo].[JobTypeMaster] (
    [JobTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [JobTypeText] VARCHAR (100)    NOT NULL,
    [CompanyID]   TINYINT          CONSTRAINT [DF_JobTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [ISActive]    BIT              NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobTypeMaster] PRIMARY KEY CLUSTERED ([JobTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

