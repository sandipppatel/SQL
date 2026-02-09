CREATE TABLE [dbo].[EmailSentTypeMaster] (
    [EmailSentTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailSentTypeText] VARCHAR (50)     NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_EmailSentTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailSentTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

