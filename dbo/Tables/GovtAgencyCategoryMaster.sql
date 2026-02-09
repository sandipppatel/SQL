CREATE TABLE [dbo].[GovtAgencyCategoryMaster] (
    [GovtAgencyCategoryID]   INT              IDENTITY (1, 1) NOT NULL,
    [GovtAgencyCategoryText] VARCHAR (100)    NOT NULL,
    [CompanyID]              INT              NULL,
    [IsActive]               BIT              CONSTRAINT [DF_GovtAgencyCategoryMaster_IsActive] DEFAULT ((1)) NULL,
    [CreatedDate]            DATETIME         NULL,
    [CreatedBy]              INT              NULL,
    [ModifiedDate]           DATETIME         NULL,
    [ModifiedBy]             INT              NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_GovtAgencyCategoryMaster] PRIMARY KEY CLUSTERED ([GovtAgencyCategoryID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

