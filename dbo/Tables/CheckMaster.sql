CREATE TABLE [dbo].[CheckMaster] (
    [CheckID]      INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [Checks]       VARCHAR (MAX)    NOT NULL,
    [CreatedBy]    INT              NULL,
    [CreatedDate]  DATETIME         NOT NULL,
    [ModifiedBy]   INT              NULL,
    [ModifiedDate] DATETIME         NULL,
    [CompanyID]    TINYINT          CONSTRAINT [DF_CheckMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CheckMaster] PRIMARY KEY CLUSTERED ([CheckID] ASC) WITH (FILLFACTOR = 90)
);


GO

