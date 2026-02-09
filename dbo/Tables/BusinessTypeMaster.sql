CREATE TABLE [dbo].[BusinessTypeMaster] (
    [BusinessTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [BusinessTypeText] VARCHAR (100)    NOT NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_BusinessTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    [IsActive]         BIT              NULL,
    [CreatedDate]      DATETIME         NULL,
    [CreatedBy]        INT              NULL,
    [ModifiedDate]     DATETIME         NULL,
    [ModifiedBy]       INT              NULL,
    CONSTRAINT [PK_BusinessTypeMaster] PRIMARY KEY CLUSTERED ([BusinessTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

