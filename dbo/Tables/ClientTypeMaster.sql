CREATE TABLE [dbo].[ClientTypeMaster] (
    [ClientTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientType]   VARCHAR (50)     NULL,
    [CompanyID]    TINYINT          NULL,
    [CreatedDate]  DATETIME         NULL,
    [IsActive]     BIT              NULL,
    [ModifiedBy]   INT              NULL,
    [ModifiedDate] DATETIME         NULL,
    [CreatedBy]    INT              NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientTypeMaster] PRIMARY KEY CLUSTERED ([ClientTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

