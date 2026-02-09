CREATE TABLE [dbo].[StatusMaster] (
    [StatusID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [StatusName]        VARCHAR (50)     NOT NULL,
    [StatusDescription] VARCHAR (100)    NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_StatusMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    [CreatedDate]       DATETIME         NULL,
    [CreatedBy]         INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [ModifiedBy]        INT              NULL,
    CONSTRAINT [PK_StatusMaster] PRIMARY KEY CLUSTERED ([StatusID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

