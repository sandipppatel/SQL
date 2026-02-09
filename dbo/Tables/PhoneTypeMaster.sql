CREATE TABLE [dbo].[PhoneTypeMaster] (
    [PhoneTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [PhoneTypeText] VARCHAR (20)     NOT NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_PhoneTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PhoneTypeMaster] PRIMARY KEY CLUSTERED ([PhoneTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

