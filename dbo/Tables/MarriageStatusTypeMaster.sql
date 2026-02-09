CREATE TABLE [dbo].[MarriageStatusTypeMaster] (
    [MarriageStatusTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [MarriageStatusTypeText] VARCHAR (20)     NOT NULL,
    [CompanyID]              TINYINT          CONSTRAINT [DF_MarriageStatusTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MarriageStatusTypeMaster] PRIMARY KEY CLUSTERED ([MarriageStatusTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

